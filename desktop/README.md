# Hueman for Windows and Linux

Extract the entire archive to a folder you can write to. Keep the runtime folder beside the launcher. No installation, administrator access, sign-in or network connection is needed to run Hueman.

- **Windows x64** — Open `Hueman.cmd`. The desktop-wide Windows color effect applies to all displays. If the window cannot open, check the Microsoft Visual C++ x64 runtime.
- **Linux x64 or ARM64** — Run `./Hueman` in a graphical X11 session with RandR. The x64 archive requires glibc 2.28 or newer and ARM64 needs 2.39 or newer. Install your distribution's Qt XCB system libraries, including `libxcb-cursor0`, if the platform plugin fails to load. Wayland and XWayland cannot use this driver.

Choose when Day, Wind-down and Sleep start. Pick Max or Gentle, check the preview and select **Start Automatic**. **Start Paused** leaves the display alone. To revisit the schedule use **Schedule & Welcome**. Canceling keeps your current choices.

Moving either slider switches to Manual. **Ctrl+P** pauses or resumes the previous mode while the window is active. Use **Pause for…** for 15 minutes or an hour. **Quit Hueman** restores the colors in use before the filter started. Closing hides the window if a system tray is available. On other desktops minimize the window to keep filtering.

The nine presets are Health, Sleep, Reading, Programming, Biohacker, Sunglasses, Movie, Overlay and Gaming. Sleep and Biohacker are red-only. Reading uses a paper tone, Overlay uses an orange wash and Movie lifts shadows. Windows approximates the shadow lift with a linear transform. Independent monitor settings, the Dark vignette, Custom curves, solar estimates, app-specific pausing and global shortcuts are in the Mac edition.

Settings are local to your account in `Hueman/settings.json` under the Qt application configuration directory (normally `%LOCALAPPDATA%` on Windows or `~/.config` on Linux). Pause other screen color tools before using Hueman. If a display change fails, check the message, then use **Retry display**. If the process is forcibly killed, signing out and back in resets the desktop color session.

## Source and checks

From the extracted folder, run `.\Hueman.cmd --check-display` on Windows or `./Hueman --check-display` on Linux to check whether Hueman can read the current display colors without changing them. Replace the flag with `--selftest` for a simulated setup, pause and quit check. Neither command writes your preferences.

From the repository root in a Python 3.12 virtual environment, run `python -m pip install -r desktop/requirements.txt`, then `python -m desktop`. Use `python -m desktop --selftest` to check the UI against a temporary store and simulated display.

## Third-party software

The Hueman license covers Hueman. Third-party components retain their own licenses.

Hueman dynamically loads Qt, PySide6 Essentials and Shiboken6 6.9.3 by The Qt Company and contributors under the [GNU LGPL v3](licenses/LGPL-3.0-only.txt), which incorporates the [GNU GPL v3](licenses/GPL-3.0-only.txt). The archive includes both texts. You may replace these libraries with compatible modified versions and reverse engineer the application to debug those modifications. Quit Hueman, keep a backup and replace the shared libraries under `runtime/Lib/site-packages` on Windows or `runtime/lib/python3.12/site-packages` on Linux.

Download the corresponding [Qt 6.9.3 source](https://download.qt.io/archive/qt/6.9/6.9.3/single/qt-everywhere-src-6.9.3.tar.xz) and [PySide6 and Shiboken6 source](https://download.qt.io/official_releases/QtForPython/pyside6/PySide6-6.9.3-src/pyside-setup-everywhere-src-6.9.3.tar.xz).

The Python 3.12.16 runtime includes its license. On Linux, Hueman adjusts the Python build configuration to use the extracted directory. The Linux runtime also includes [python-xlib 0.33](https://pypi.org/project/python-xlib/0.33/#files) and [six 1.17.0](https://pypi.org/project/six/1.17.0/#files) with license files inside their `.dist-info` directories.
