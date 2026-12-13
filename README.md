<div align="center">
  <img src="Resources/AppIcon-preview.png" width="128" height="128" alt="Hueman">
  <h1>Hueman</h1>
  <p><strong>Screens run long. Eyes shouldn’t have to.</strong></p>
  <p>Hueman eases screen light across day, wind-down, and sleep.</p>
  <p>
    <a href="https://github.com/Sheshiyer/hueman/releases"><img alt="Release" src="https://img.shields.io/github/v/release/Sheshiyer/hueman?include_prereleases&label=release&color=F87060"></a>
    <img alt="macOS 26+" src="https://img.shields.io/badge/macOS-26%2B-102542?logo=apple&logoColor=white">
    <img alt="Windows x64" src="https://img.shields.io/badge/Windows-x64-102542">
    <img alt="Linux X11" src="https://img.shields.io/badge/Linux-X11-102542">
    <img alt="Swift 6.2" src="https://img.shields.io/badge/Swift-6.2-F05138?logo=swift&logoColor=white">
    <img alt="SwiftUI" src="https://img.shields.io/badge/UI-SwiftUI-black">
    <img alt="License" src="https://img.shields.io/badge/license-Source%20Available-0A84FF">
    <a href="https://github.com/Sheshiyer/hueman/stargazers"><img alt="Stars" src="https://img.shields.io/github/stars/Sheshiyer/hueman?style=social"></a>
  </p>
</div>

## Why

Most of us live under screens for twelve hours or more. The light stays harsh and noon-bright long after the day should ease. Hueman warms and softens that light along the hours you set — day, wind-down, sleep — so long stretches feel easier on your eyes.

- Offline. No account.
- Settings stay on this computer in a local JSON file.
- No location permission, analytics, or network for filtering.

## Hueman 2.1.0

Set a daily schedule, pick a preset and choose Max or Gentle warmth. Adjust the screen manually, pause for a set time or turn on reminders to look away.

| System | Local package in `dist/` | Open |
|---|---|---|
| macOS 26+ on Apple silicon | `HuemanBar-2.1.0.dmg` or `HuemanBar-2.1.0.zip` | HuemanBar.app |
| Windows x64 preview | `HuemanBar-2.1.0-windows-x64.zip` | Extract the folder and open `Hueman.cmd` |
| Linux X11 preview | `HuemanBar-2.1.0-linux-x64.tar.gz` or `HuemanBar-2.1.0-linux-arm64.tar.gz` | Extract the folder and run `./Hueman` |

The previews include their runtime and apply one of nine presets to all monitors together. Linux needs X11 with RandR. Wayland and XWayland are unsupported. See the [desktop guide](desktop/README.md) for system libraries, shortcuts and display checks.

The Mac edition adds independent monitor settings, Dark and Custom presets, time zone estimates, app-specific pauses, global shortcuts and login options. The `com.thoughtseed.huemanbar` bundle and `huemanbar://` links are unchanged. To build and install from source on a Mac, run `./build.sh --open`.

This is a **local release candidate**. Public distribution is on hold for Apple signing and notarization, and the Windows display effect still needs a native hardware check. See the [release notes](CHANGELOG.md).

## First run

1. Choose when Day and Wind-down start. Include Sleep if you want a third phase. Sleep can start after midnight.
2. Choose a preset and compare Max and Gentle in the preview. The preview leaves your display alone.
3. Review your choices, opt into reminders and choose **Start Automatic**. **Start Paused** discards the draft and leaves filtering off.

**Back** keeps edits. To revisit the setup, choose **Replay Welcome** on Mac or **Schedule & Welcome** on Windows and Linux. Canceling a replay keeps your existing settings.

## Screenshots

All three welcome steps, sidebar pages and Settings tabs are in [`docs/screenshots/`](docs/screenshots/).

<p align="center">
  <img src="docs/screenshots/presets-light.png" width="48%" alt="Presets (light)">
  <img src="docs/screenshots/schedule-dark.png" width="48%" alt="Schedule (dark)">
</p>

<p align="center">
  <img src="docs/screenshots/desktop-welcome.png" width="48%" alt="Set local hours on Linux X11">
  <img src="docs/screenshots/desktop-window.png" width="48%" alt="Desktop controls with no system tray">
</p>

## Develop

```bash
# unit tests
swift test --scratch-path ~/Library/Developer/HuemanBar/test-build

# self-test against a /tmp store (never the real Application Support DB)
tools/selftest.sh

# UI snapshots + grid lint
tools/snap.sh
tools/grid-lint.sh
swift tools/check-layout.swift docs/screenshots/*-layout.json
```

Build the Mac app with Xcode and Swift 6.2. Use `./build.sh --no-install` for a build confined to `dist/`. The Swift package also runs the engine tests and exports presets on Linux. After changing the preset data, regenerate it with `swift run HuemanCatalog > desktop/catalog.json`.

In a Python 3.12 virtual environment on Windows or Linux, run these commands from the project root.

```sh
python -m pip install -r desktop/requirements.txt
python -m unittest discover -s Tests/Desktop -v
python -m desktop --selftest
python -m desktop
```

For local packaging, use a Mac with Python 3.12+ and `uv`. The desktop builder checks wheel hashes. The Mac builder leaves the installed app in place. Signing requirements and the public release process are in [release-contract.json](release-contract.json).

```sh
python3 tools/package-desktop.py windows-x64
python3 tools/package-desktop.py linux-x64
python3 tools/package-desktop.py linux-arm64
tools/package.sh
python3 tools/check-packages.py
(cd dist && shasum -a 256 -c SHA256SUMS)
```

## Brand

Desert Sand `#F87060` · Dark Blue `#102542` · day-arc mark.

Full kit, guidelines, and Creator Studio loops: [`brand/`](brand/).

## Privacy

Filtering is local. No cloud accounts, no telemetry. Comfort language only — no medical or clinical claims.

## License

Source-available — see [LICENSE](LICENSE). © Thoughtseed Private Limited.
