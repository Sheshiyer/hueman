import ctypes
from dataclasses import replace
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")
from PySide6.QtWidgets import QApplication
from desktop.app import Hueman
from desktop.displays import DisplaySession, Windows, native_driver
from desktop.engine import DATA, PHASES, PRESETS, Settings
from desktop.welcome import Welcome


class ScheduleTests(unittest.TestCase):
    def test_wraparound_and_sleep_switch(self):
        schedule = Settings(sleep=60)
        schedule.validate()
        self.assertEqual(schedule.look(30).kelvin, 3400)
        self.assertEqual(schedule.look(90).kelvin, 3050)
        self.assertEqual(schedule.look(240).kelvin, 2700)
        self.assertEqual(replace(schedule, use_sleep=False).look(240).kelvin, 3400)
        self.assertEqual(replace(schedule, mode="manual", kelvin=4200).look(240).kelvin, 4200)
        self.assertIsNone(replace(schedule, paused=True).look(240))

    def test_corrupt_or_unsafe_data_cannot_drive_display(self):
        for fields in (dict(day=1140), dict(sleep=1139), dict(day=-1), dict(transition=0),
                       dict(brightness=0), dict(kelvin=10001), dict(kelvin=True), dict(paused="false"),
                       dict(preset="unknown"), dict(tier="other"), dict(mode="invalid")):
            with self.subTest(fields=fields), self.assertRaises(ValueError):
                Settings(**fields).validate()

    def test_gamma_and_matrix(self):
        for name in PRESETS:
            look = Settings(preset=name).look(1270)
            ramps = look.ramps(1024)
            self.assertEqual(len(ramps[2]), 1024)
            self.assertTrue(all(0 <= value <= 65535 for channel in ramps for value in channel))
            self.assertEqual(len(look.matrix()), 25)
        day = Settings(mode="manual", kelvin=6500, brightness=100).look(0)
        identity = [float(i % 6 == 0) for i in range(25)]
        self.assertEqual(day.matrix(), identity)
        red = Settings(preset="biohacker").look(720)
        self.assertEqual((red.matrix()[0], red.matrix()[20]), (-1, 1))
        self.assertEqual(red.ramps(256)[0][0], 65535)
        self.assertEqual(red.ramps(256)[2][0], 0)

    @unittest.skipUnless(shutil.which("swift"), "Run on a Swift build host")
    def test_swift_catalog_and_schedule_parity(self):
        command = ["swift", "run", "HuemanCatalog"]
        self.assertEqual(json.loads(subprocess.check_output(command)), DATA)
        output = subprocess.check_output([*command, "--samples"], text=True)
        checked = 0
        for line in output.splitlines():
            preset, tier, minute, phase, kelvin, brightness = line.split()
            if preset in PRESETS:
                look = Settings(preset=preset, tier=tier).look(int(minute))
                self.assertEqual((PHASES[look.phase], look.kelvin, look.brightness),
                                 (phase, int(kelvin), int(brightness)), line)
                checked += 1
        self.assertEqual(checked, len(PRESETS) * 2 * 96)


class Screens:
    name = "Test displays"

    def __init__(self):
        self.colors = [21, 32]

    def outputs(self):
        return range(len(self.colors))

    def read(self, output):
        return self.colors[output]

    def target(self, look, original):
        return look.kelvin

    def write(self, output, value):
        self.colors[output] = value

    def close(self):
        pass


class DisplayTests(unittest.TestCase):
    def test_read_only_probe_rejects_absent_outputs(self):
        screens = Screens()
        with patch.object(screens, "write") as write:
            session = DisplaySession(screens)
            self.assertEqual(session.check(), 2)
            screens.colors.clear()
            with self.assertRaisesRegex(RuntimeError, "No active display"):
                session.check()
            session.close()
            write.assert_not_called()

    def test_restore_every_screen_and_respect_new_calibration(self):
        screens = Screens()
        session = DisplaySession(screens)
        session.apply(Settings().look(720))
        self.assertEqual(screens.colors, [5000, 5000])
        session.apply(Settings().look(1200))
        session.apply(None)
        self.assertEqual(screens.colors, [21, 32])
        session.apply(Settings().look(720))
        screens.colors[1] = 75
        session.close()
        self.assertEqual(screens.colors, [21, 75])

    def test_partial_failure_rolls_back(self):
        screens = Screens()
        original = screens.write

        def write(output, value):
            if output == 1 and value == 5000:
                raise RuntimeError("write denied")
            original(output, value)

        screens.write = write
        with self.assertRaisesRegex(RuntimeError, "denied"):
            DisplaySession(screens).apply(Settings().look(720))
        self.assertEqual(screens.colors, [21, 32])

    def test_windows_float_matrix_is_restored_exactly(self):
        # Exercise the actual ctypes pointer exchange without touching a real desktop.
        baseline = Windows.Matrix(*[float(i % 6 == 0) for i in range(25)])
        baseline[6] = 0.83
        live = Windows.Matrix(*baseline)

        def get(pointer):
            ctypes.memmove(pointer, live, ctypes.sizeof(live))
            return 1

        def set_color(pointer):
            ctypes.memmove(live, pointer, ctypes.sizeof(live))
            return 1

        with patch.object(ctypes, "WinDLL", create=True) as dll:
            api = dll.return_value
            api.MagGetFullscreenColorEffect.side_effect = get
            api.MagSetFullscreenColorEffect.side_effect = set_color
            session = DisplaySession(Windows())
            session.apply(Settings().look(720))
            self.assertNotEqual(list(live), list(baseline))
            session.close()
            self.assertEqual(list(live), list(baseline))
            api.MagUninitialize.assert_called_once()

    def test_wayland_never_uses_an_xwayland_ramp(self):
        with patch.object(sys, "platform", "linux"), patch.dict(os.environ, WAYLAND_DISPLAY="wayland-0", DISPLAY=":0"):
            with self.assertRaisesRegex(RuntimeError, "Wayland"):
                native_driver()

    @unittest.skipUnless(shutil.which("xvfb-run"), "Needs an isolated virtual X server")
    def test_real_randr_roundtrip_only_inside_xvfb(self):
        subprocess.run(["xvfb-run", "-a", sys.executable, "-c", """
from desktop.displays import X11, DisplaySession
from desktop.engine import Settings
observer = X11()  # Hold the server open. Xvfb resets when its last client disconnects.
display = X11()
output, = display.outputs()
size = len(observer.read(output)[0])
original = Settings(mode="manual", kelvin=5100, brightness=95).look(720).ramps(size)
observer.write(output, original)
session = DisplaySession(display)
look = Settings().look(720)
session.apply(look)
assert display.read(output) == look.ramps(len(original[0])) != original
session.apply(None)
assert display.read(output) == original
session.apply(look)
session.close()
assert observer.read(output) == original
observer.close()
"""], check=True)


class WelcomeTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.app = QApplication.instance() or QApplication([])

    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.path = Path(directory.name) / "settings.json"

    def test_draft_back_save_and_replay(self):
        original = Settings(mode="manual", kelvin=4321)
        original.save(self.path)
        dialog = Welcome(None, original, "test", lambda s: s.save(self.path))
        dialog.times[2].setTime(dialog.times[1].time())
        self.assertFalse(dialog.forward.isEnabled())
        dialog.use_sleep.click()
        dialog.forward.click()
        dialog.curve.setCurrentIndex(1)
        dialog.back.click()
        self.assertEqual(dialog.draft().tier, "standard")
        self.assertEqual(Settings.load(self.path), original)
        dialog.forward.click()
        dialog.forward.click()
        dialog.forward.click()
        updated = Settings.load(self.path)
        self.assertFalse(updated.use_sleep)
        self.assertEqual((updated.mode, updated.kelvin, updated.tier), ("manual", 4321, "standard"))
        replay = Welcome(None, updated, "test", lambda s: s.save(self.path))
        replay.curve.setCurrentIndex(0)
        replay.reject()
        self.assertEqual(Settings.load(self.path), updated)

    def test_phase_preview_follows_the_draft_and_resets_when_sleep_is_hidden(self):
        dialog = Welcome(None, None, "test", lambda s: s.save(self.path))
        self.assertTrue(all(not image.isNull() for image in dialog.arc.sky.images))
        dialog.arc.phases[2].click()
        self.assertEqual(dialog.arc.sky.phase, 2)
        self.assertIn("Sleep", dialog.arc.sky.detail.text())
        dialog.use_sleep.click()
        self.assertTrue(dialog.arc.phases[2].isHidden())
        self.assertTrue(dialog.arc.phases[1].isChecked())
        self.assertEqual(dialog.arc.sky.phase, 1)
        self.assertFalse(self.path.exists())

    def test_first_skip_pauses_and_drops_changes(self):
        dialog = Welcome(None, None, "test", lambda s: s.save(self.path))
        dialog.curve.setCurrentIndex(1)
        dialog.cancel.click()
        self.assertEqual(Settings.load(self.path), Settings(paused=True))

    def test_unavailable_display_saves_paused(self):
        dialog = Welcome(None, None, "No display", lambda s: s.save(self.path), available=False)
        dialog.forward.click()
        dialog.forward.click()
        self.assertIn("Paused", dialog.summary.text())
        dialog.forward.click()
        self.assertTrue(Settings.load(self.path).paused)

    def test_storage_failure_keeps_draft_and_does_not_accept(self):
        def denied(settings):
            raise OSError("No space")

        dialog = Welcome(None, None, "test", denied)
        dialog.curve.setCurrentIndex(1)
        for _ in range(3):
            dialog.forward.click()
        self.assertIsNone(dialog.choice)
        self.assertEqual(dialog.draft().tier, "standard")
        self.assertIn("No space", dialog.error.text())
        self.assertFalse(self.path.exists())

    def test_storage_failure_does_not_prevent_pause(self):
        screens = Screens()
        Settings().save(self.path)
        window = Hueman(self.path, lambda: screens, tray=False)
        window.start()
        with patch.object(Settings, "save", side_effect=OSError("No space")):
            window.pause_for(15)
            self.assertEqual(screens.colors, [21, 32])
            with patch("desktop.app.time.time", return_value=window.settings.resume_at + 1):
                window.tick()
                self.assertTrue(window.settings.paused)
                self.assertEqual(window.settings.resume_at, 0)
        window.shutdown()

    def test_expired_pause_and_quit_restore(self):
        screens = Screens()
        Settings(mode="manual", kelvin=4111, paused=True, resume_at=1).save(self.path)
        window = Hueman(self.path, lambda: screens, tray=False)
        window.start()
        self.assertEqual(screens.colors, [4111, 4111])
        window.brightness.setValue(61)
        window.manual()
        self.assertEqual(Settings.load(self.path).kelvin, 4111)
        window.pause_for(15)
        self.assertEqual(screens.colors, [21, 32])
        window.toggle_pause()
        self.assertEqual(screens.colors, [4111, 4111])
        window.shutdown()
        self.assertEqual(screens.colors, [21, 32])
