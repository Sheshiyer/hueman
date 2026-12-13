"""Run with python -m desktop. Self-test uses a temporary store and an in-memory screen."""

import os
from pathlib import Path
import signal
import sys
import tempfile

from .engine import Settings

ROOT = Path(__file__).resolve().parent.parent
VERSION = (ROOT / "VERSION").read_text(encoding="utf-8").strip()


def selftest(app):
    from .app import Hueman
    from .welcome import Welcome

    class Screen:
        name = "Test display"
        ramp = (1, 2, 3)
        def outputs(self): return (0,)
        def read(self, output): return self.ramp
        def target(self, look, original): return look.ramps(256)
        def write(self, output, value): self.ramp = value
        def close(self): pass

    with tempfile.TemporaryDirectory() as directory:
        screen = Screen()
        path = Path(directory) / "settings.json"
        window = Hueman(path, lambda: screen, tray=False)
        window.show()
        dialog = Welcome(window, None, screen.name, lambda settings: settings.save(path))
        dialog.show()
        app.processEvents()
        dialog.curve.setCurrentIndex(1)
        dialog.forward.click()
        dialog.forward.click()
        assert not path.exists() and screen.ramp == (1, 2, 3)
        dialog.forward.click()
        assert Settings.load(path).tier == "standard"
        window.start()
        assert len(screen.ramp[0]) == 256
        window.pause.click()
        assert screen.ramp == (1, 2, 3) and Settings.load(path).paused
        window.pause.click()
        assert screen.ramp != (1, 2, 3)
        window.shutdown()
        assert screen.ramp == (1, 2, 3)
        print(f"Hueman {VERSION} self-test passed (simulated display)")
        return 0


def main():
    if "--version" in sys.argv:
        print(VERSION)
        return 0
    if "--check-display" in sys.argv:
        from .displays import DisplaySession, native_driver
        try:
            session = DisplaySession(native_driver())
            try:
                count = session.check()
                print(f"{session.driver.name} · {count} readable color table(s). No changes made.")
                return 0
            finally:
                session.close()
        except Exception as error:
            print(f"Filter unavailable. {error}", file=sys.stderr)
            return 1
    testing = "--selftest" in sys.argv
    if testing:
        os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")
    elif sys.platform.startswith("linux") and not os.environ.get("DISPLAY"):
        print("Open Hueman in an X11 desktop session. Wayland is unsupported.", file=sys.stderr)
        return 1
    from PySide6.QtCore import QLockFile, QStandardPaths
    from PySide6.QtGui import QIcon
    from PySide6.QtWidgets import QApplication, QMessageBox
    from .app import Hueman

    app = QApplication(sys.argv)
    app.setApplicationName("Hueman")
    app.setApplicationVersion(VERSION)
    app.setWindowIcon(QIcon(str(ROOT / "Resources" / "AppIcon-preview.png")))
    if testing:
        return selftest(app)
    directory = Path(QStandardPaths.writableLocation(QStandardPaths.StandardLocation.AppConfigLocation))
    directory.mkdir(parents=True, exist_ok=True)
    lock = QLockFile(str(directory / "hueman.lock"))
    lock.setStaleLockTime(0)
    if not lock.tryLock():
        QMessageBox.information(None, "Hueman", "Hueman can’t open its settings. Check for a running copy in the system tray.")
        return 1
    window = Hueman(directory / "settings.json")
    signal.signal(signal.SIGINT, lambda *_: app.quit())
    signal.signal(signal.SIGTERM, lambda *_: app.quit())
    app.aboutToQuit.connect(window.shutdown)
    app.screenAdded.connect(lambda _: window.tick(force=True))
    app.screenRemoved.connect(lambda _: window.tick(force=True))
    try:
        window.show()
        window.start()
        return app.exec()
    finally:
        window.shutdown()
        lock.unlock()


if __name__ == "__main__":
    sys.exit(main())
