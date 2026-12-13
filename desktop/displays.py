"""Display state belongs to this process only until pause, quit or another color tool takes over."""

import ctypes
import os
import sys


class Windows:
    name = "Windows · all displays"
    Matrix = ctypes.c_float * 25

    def __init__(self):
        self.api = ctypes.WinDLL("Magnification.dll", winmode=0x800)  # System32
        self.api.MagGetFullscreenColorEffect.argtypes = [ctypes.POINTER(self.Matrix)]
        self.api.MagSetFullscreenColorEffect.argtypes = [ctypes.POINTER(self.Matrix)]
        if not self.api.MagInitialize():
            raise RuntimeError("Windows color effects are unavailable in this session.")

    def outputs(self):
        return ("desktop",)

    def read(self, output):
        result = self.Matrix()
        if not self.api.MagGetFullscreenColorEffect(ctypes.byref(result)):
            raise RuntimeError("Couldn’t read the Windows color effect.")
        return tuple(result)

    def target(self, look, original):
        return tuple(self.Matrix(*look.matrix()))

    def write(self, output, values):
        if not self.api.MagSetFullscreenColorEffect(ctypes.byref(self.Matrix(*values))):
            raise RuntimeError("Windows declined the color change.")

    def close(self):
        self.api.MagUninitialize()


class X11:
    name = "X11 · all displays"

    def __init__(self):
        from Xlib.display import Display

        self.x = Display()
        if not self.x.has_extension("RANDR"):
            self.x.close()
            raise RuntimeError("Your X server does not support RandR.")
        self.x.set_error_handler(self.on_error)
        self.error = None

    def on_error(self, error, request):
        self.error = error

    def outputs(self):
        # Cloned monitors share a CRTC. Touch each active ramp once.
        active = []
        for i in range(self.x.screen_count()):
            resources = self.x.screen(i).root.xrandr_get_screen_resources_current()
            for crtc in resources.crtcs:
                info = self.x.xrandr_get_crtc_info(crtc, resources.config_timestamp)
                if info.mode and info.outputs:
                    active.append(crtc)
        return active

    def read(self, output):
        ramp = self.x.xrandr_get_crtc_gamma(output)
        channels = tuple(map(tuple, (ramp.red, ramp.green, ramp.blue)))
        size = len(channels[0])
        if not 2 <= size <= 65535 or any(len(channel) != size for channel in channels):
            raise RuntimeError("This display does not expose a usable color ramp.")
        return channels

    def target(self, look, original):
        return look.ramps(len(original[0]))

    def write(self, output, values):
        self.error = None
        self.x.xrandr_set_crtc_gamma(output, len(values[0]), *values)
        self.x.sync()
        if self.error is not None:
            raise RuntimeError("The X server rejected a display change.") from self.error

    def close(self):
        self.x.close()


def native_driver():
    if sys.platform == "win32":
        return Windows()
    if sys.platform.startswith("linux"):
        if os.environ.get("XDG_SESSION_TYPE", "").lower() == "wayland" or os.environ.get("WAYLAND_DISPLAY"):
            raise RuntimeError("Wayland controls screen color. Sign in to an X11 session to use Hueman.")
        if not os.environ.get("DISPLAY"):
            raise RuntimeError("Open Hueman in an X11 desktop session.")
        return X11()
    raise RuntimeError("On macOS, open the native Hueman app.")


class DisplaySession:
    def __init__(self, driver):
        self.driver = driver
        self.owned = {}

    def check(self):
        outputs = self.driver.outputs()
        if not outputs:
            raise RuntimeError("No active display. Connect a monitor and retry.")
        for output in outputs:
            self.driver.read(output)
        return len(outputs)

    def apply(self, look):
        if look is None:
            self.restore()
            return
        try:
            outputs = self.driver.outputs()
            if not outputs:
                raise RuntimeError("No active display. Connect a monitor and retry.")
            for output in outputs:
                current = self.driver.read(output)
                original, previous = self.owned.get(output, (current, current))
                if current != previous:
                    self.owned.pop(output, None)
                    raise RuntimeError("Another app changed screen color. Pause that app and retry.")
                target = self.driver.target(look, original)
                if current == target:
                    continue
                self.owned[output] = (original, target)
                self.driver.write(output, target)
                observed = self.driver.read(output)
                if observed != target:
                    self.owned[output] = (original, observed)
                    raise RuntimeError("The display did not accept this color setting.")
        except Exception:
            self.restore()
            raise

    def restore(self):
        failures = []
        for output, (original, last) in list(self.owned.items()):
            try:
                # Leave a newer external calibration alone.
                if self.driver.read(output) == last:
                    self.driver.write(output, original)
                    if self.driver.read(output) != original:
                        raise RuntimeError("Display restoration failed.")
                del self.owned[output]
            except Exception as error:
                failures.append(error)
        if failures:
            raise RuntimeError("Couldn’t restore all displays. Reconnect them and retry.") from failures[0]

    def close(self):
        try:
            self.restore()
        finally:
            self.driver.close()
