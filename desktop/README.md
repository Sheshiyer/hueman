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

From the repository root in a Python 3.12 virtual environment, run `python -m pip install -r desktop/requirements.txt`, then `python -m desktop`. Use `python -m desktop --selftest` to check the UI against a temporary store and simulated display. The application uses Python, Qt for Python (PySide6 Essentials and Shiboken6) and on Linux python-xlib and six. Their license files are included with the runtime distributions. See the [Qt for Python project](https://code.qt.io/cgit/pyside/pyside-setup.git/) for Qt bindings and [Qt sources](https://download.qt.io/archive/qt/) for Qt.
