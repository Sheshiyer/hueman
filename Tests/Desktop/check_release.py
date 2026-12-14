"""Exercise a published archive using its bundled runtime on disposable GitHub desktops."""

import hashlib
import os
from pathlib import Path
import platform
import subprocess
import sys
import tarfile
import tempfile
import zipfile

WINDOWS = sys.platform == "win32"


def verify_download(target, destination):
    version = Path("VERSION").read_text().strip()
    stem = f"HuemanBar-{version}-{target}"
    filename = stem + (".zip" if WINDOWS else ".tar.gz")
    url = f"https://github.com/Sheshiyer/hueman/releases/download/v{version}/"

    def fetch(name, expected):
        path = destination / name
        subprocess.run(["curl", "--disable", "--proto", "=https", "--proto-redir", "=https",
                        "--retry", "3", "-fsSL", url + name, "-o", path], check=True, timeout=240)
        with path.open("rb") as stream:
            digest = hashlib.file_digest(stream, "sha256").hexdigest()
        if digest != expected:
            raise ValueError(f"Checksum mismatch for {name}")
        print(f"Verified {name} {digest}", flush=True)
        return path

    checksums = fetch("SHA256SUMS", os.environ["HUEMAN_CHECKSUMS_SHA256"])
    hashes = {name: digest for digest, name in (line.split() for line in checksums.read_text().splitlines())}
    archive = fetch(filename, hashes[filename])
    if WINDOWS:
        with zipfile.ZipFile(archive) as package:
            package.extractall(destination)
    else:
        with tarfile.open(archive) as package:
            package.extractall(destination, filter="data")
    root = destination / stem
    python = root / ("runtime/python.exe" if WINDOWS else "runtime/bin/python3.12")
    launcher = ["cmd.exe", "/d", "/c", "Hueman.cmd"] if WINDOWS else ["./Hueman"]
    plugin = "windows" if WINDOWS else "xcb"

    def run(command, **extra):
        # The embedded Windows console uses the system code page when piped.
        return subprocess.run(command, cwd=root, timeout=90, capture_output=True, text=True,
                              errors="backslashreplace",
                              env={**os.environ, "QT_QPA_PLATFORM": plugin, **extra})

    for flag, expected in [("--selftest", f"Hueman {version} self-test passed"), ("--check-display", "readable color table")]:
        result = run([*launcher, flag])
        print((result.stdout + result.stderr).strip(), flush=True)
        if result.returncode or expected not in result.stdout:
            raise RuntimeError(f"Launcher failed {flag}")
    if not WINDOWS:
        result = run([*launcher, "--check-display"], XDG_SESSION_TYPE="wayland")
        if result.returncode != 1 or "Wayland" not in result.stderr:
            raise RuntimeError("Expected a clean refusal in a Wayland session")
        print("Wayland guard passed")

    # Isolated mode prevents imports from the checkout or the runner's site-packages.
    subprocess.run([python, "-IB", Path(__file__).resolve(), target, "--probe"], cwd=root, check=True,
                   timeout=90, env={**os.environ, "QT_QPA_PLATFORM": plugin})


def probe(target):
    from PySide6.QtWidgets import QApplication
    import desktop
    from desktop.app import Hueman
    from desktop.displays import native_driver
    from desktop.engine import PRESETS, Settings

    # Windows temp paths may use an 8.3 alias. Compare file identity, not path spelling.
    runtime = Path.cwd() / "runtime"
    site = runtime / ("Lib" if WINDOWS else "lib/python3.12") / "site-packages"
    assert Path(desktop.__file__).samefile(site / "desktop/__init__.py")
    assert Path(sys.executable).samefile(runtime / ("python.exe" if WINDOWS else "bin/python3.12"))
    arch = {"aarch64": "arm64", "arm64": "arm64", "amd64": "x64", "x86_64": "x64"}[platform.machine().lower()]
    assert target == ("windows-" if WINDOWS else "linux-") + arch
    app = QApplication([])
    assert app.platformName() == ("windows" if WINDOWS else "xcb")
    print(f"Bundled Python {platform.python_version()}, {platform.machine()}, Qt {app.platformName()}", flush=True)

    path = Path.cwd() / "test-settings.json"
    Settings(mode="manual", kelvin=4100, brightness=78, paused=True).save(path)
    window = Hueman(path, tray=False)
    window.show()
    window.start()
    app.processEvents()
    assert not window.failed, window.message.text()
    screen = window.session.driver
    outputs = tuple(screen.outputs())
    assert len(outputs) == (1 if WINDOWS else 2), outputs

    def read(driver):
        return {output: driver.read(output) for output in outputs}

    # Xvfb can start with empty ramps. Seed distinct calibrations on both screens.
    if not WINDOWS:
        for i, output in enumerate(outputs):
            size = len(screen.read(output)[0])
            screen.write(output, Settings(mode="manual", kelvin=5300 + 300 * i).look(720).ramps(size))
    original = read(screen)
    try:
        window.pause.click()
        assert not window.failed and not window.settings.paused, window.message.text()
        active = read(screen)
        assert all(active[key] != original[key] for key in outputs)
        window.pause_for(15)
        assert read(screen) == original and Settings.load(path).paused
        window.pause.click()
        assert read(screen) == active and not Settings.load(path).paused
        window.temperature.setValue(3900)
        window.brightness.setValue(71)
        window.manual()
        assert not window.failed and read(screen) != active, window.message.text()
        print(f"Manual controls, timed pause, restore and resume passed on {len(outputs)} color table(s)")
        for preset in PRESETS:
            for tier in ("standard", "pro"):
                window.change(mode="automatic", preset=preset, tier=tier)
                assert not window.failed, (preset, tier, window.message.text())
                assert read(screen) == {key: screen.target(window.last_look, original[key]) for key in outputs}
        print(f"Verified {len(PRESETS)} presets on both curves")
        window.change(mode="manual", preset="health", kelvin=4100, brightness=78)
        assert not window.failed and read(screen) == active
    finally:
        window.shutdown()
    observer = native_driver()
    try:
        assert read(observer) == original, "Display colors differed after quitting"
    finally:
        observer.close()
    print(f"PASS {target} exact color restoration after shutdown")


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    if os.environ.get("RUNNER_ENVIRONMENT") != "github-hosted" or not __debug__:
        sys.exit("This check changes display colors and requires a disposable GitHub-hosted runner.")
    if sys.argv[2:] == ["--probe"]:
        probe(sys.argv[1])
    else:
        with tempfile.TemporaryDirectory(prefix="Hueman release ") as folder:
            verify_download(sys.argv[1], Path(folder))
