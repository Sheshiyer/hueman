<div align="center">
  <img src="Resources/AppIcon-preview.png" width="128" height="128" alt="Hueman">
  <h1>Hueman</h1>
  <p><strong>Screens run long. Eyes shouldn’t have to.</strong></p>
  <p>Hueman eases screen light across day, wind-down, and sleep.</p>
  <p>
    <a href="https://github.com/Sheshiyer/hueman/releases"><img alt="Release" src="https://img.shields.io/github/v/release/Sheshiyer/hueman?label=release&color=F87060"></a>
    <img alt="macOS 26+" src="https://img.shields.io/badge/macOS-26%2B-102542?logo=apple&logoColor=white">
    <img alt="Windows x64" src="https://img.shields.io/badge/Windows-x64-102542">
    <img alt="Linux X11" src="https://img.shields.io/badge/Linux-X11-102542">
    <img alt="Swift 6.2" src="https://img.shields.io/badge/Swift-6.2-F05138?logo=swift&logoColor=white">
    <img alt="SwiftUI" src="https://img.shields.io/badge/UI-SwiftUI-black">
    <img alt="License" src="https://img.shields.io/badge/license-Source%20Available-0A84FF">
    <a href="https://github.com/Sheshiyer/hueman/stargazers"><img alt="Stars" src="https://img.shields.io/github/stars/Sheshiyer/hueman?style=social"></a>
  </p>
</div>

Choose your hours once. Hueman warms and dims your displays as the day winds down. Move either slider for manual control, pause until tomorrow, or take a timed break. It works offline without an account or location access.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/presets-dark.png">
    <img src="docs/screenshots/presets-light.png" width="900" alt="Hueman for Mac during wind-down, with live warmth, brightness, eleven presets and a break timer">
  </picture>
</p>

## Download Hueman 2.1.0

**Stable on macOS, Windows x64 and Linux X11.** Choose your platform below. The Windows and Linux archives include their runtime.

[**Release notes**](https://github.com/Sheshiyer/hueman/releases/tag/v2.1.0) · [What changed](CHANGELOG.md) · [SHA-256 checksums](https://github.com/Sheshiyer/hueman/releases/download/v2.1.0/SHA256SUMS)

| System | Download | Launch |
|---|---|---|
| macOS 26+ · Apple silicon | [DMG](https://github.com/Sheshiyer/hueman/releases/download/v2.1.0/HuemanBar-2.1.0.dmg) · [ZIP](https://github.com/Sheshiyer/hueman/releases/download/v2.1.0/HuemanBar-2.1.0.zip) | Drag HuemanBar to Applications and open it |
| Windows · x64 | [ZIP](https://github.com/Sheshiyer/hueman/releases/download/v2.1.0/HuemanBar-2.1.0-windows-x64.zip) | Extract the folder and open `Hueman.cmd` |
| Linux X11 · x64 | [tar.gz](https://github.com/Sheshiyer/hueman/releases/download/v2.1.0/HuemanBar-2.1.0-linux-x64.tar.gz) | Extract the folder and run `./Hueman` |
| Linux X11 · ARM64 | [tar.gz](https://github.com/Sheshiyer/hueman/releases/download/v2.1.0/HuemanBar-2.1.0-linux-arm64.tar.gz) | Extract the folder and run `./Hueman` |

The Mac app and disk image are Developer ID signed and Apple notarized. The Windows package is unsigned. Linux requires X11 with RandR. Wayland and XWayland are unsupported.

> **Display testing** · [All three Windows and Linux downloads](https://github.com/Sheshiyer/hueman/actions/runs/49224846078) restored their original colors exactly after pause and quit on virtual displays. Physical monitors remain unverified on Windows and Linux.

If you downloaded the December 13 preview, download 2.1.0 again to get the redesign. The [original build and checksums](https://github.com/Sheshiyer/hueman/releases/tag/v2.1.0-rc.1) remain available.

### Which features are available?

Windows and Linux include the runtime and apply one of nine presets to all monitors together. Keep the extracted folder intact. See the [desktop guide](desktop/README.md) for system libraries, shortcuts, the read-only display check and third-party licenses.

Mac adds independent monitor settings, Dark and Custom presets, time zone estimates, app-specific pauses, global shortcuts and login options. Existing Mac users keep their settings.

## First run

1. Choose when Day and Wind-down start. Include Sleep if you want a third phase. Sleep can start after midnight.
2. Choose a preset and compare Max and Gentle in the preview. The preview leaves your display alone.
3. Review your choices, set reminders and choose **Start Automatic**. **Start Paused** discards the draft and leaves filtering off.

**Back** keeps edits. To revisit the setup, choose **Replay Welcome** on Mac or **Schedule & Welcome** on Windows and Linux. Canceling a replay keeps your existing settings.

<p align="center">
  <img src="docs/screenshots/onboarding-dark.png" width="48%" alt="Choose local Day, Wind-down and Sleep hours">
  <img src="docs/screenshots/onboarding-2-light.png" width="48%" alt="Preview a preset and choose Max or Gentle">
</p>

## Screenshots

### On Mac

- **My light** shows the active preset, current phase and next change. Adjusting either slider switches to Manual and keeps the other value.
- **Schedule** plots the day’s temperature and brightness. Use **Preview on display** in Automatic to try another time. Leaving Schedule ends the preview.
- **Eye rest** lets you time a break or choose apps that need original colors. The menu bar gives you the same light controls and timed pauses as the main window.

[View all screens in light and dark mode](docs/screenshots/).

<p align="center">
  <img src="docs/screenshots/schedule-dark.png" width="65%" alt="24-hour schedule with separate temperature and brightness curves">
  <img src="docs/screenshots/menu-light.png" width="29%" alt="Mac menu bar controls">
</p>

### On Windows and Linux X11

Select a phase in Welcome to compare the time, color and brightness. The screenshots below use a simulated display.

<p align="center">
  <img src="docs/screenshots/desktop-welcome.png" width="48%" alt="Welcome with a preview of wind-down hours">
  <img src="docs/screenshots/desktop-window.png" width="48%" alt="Desktop temperature and brightness controls with the current phase highlighted">
</p>

## Develop

### macOS and the Swift engine

Use Xcode and Swift 6.2 on macOS 26 or later. Run `./build.sh --open` to install and launch, or use the isolated build below. The Mac bundle ID is `com.thoughtseed.huemanbar` and the URL scheme is `huemanbar://`.

```bash
./build.sh --no-install
swift test --scratch-path ~/Library/Developer/HuemanBar/test-build

# self-test against a /tmp store (never the real Application Support DB)
tools/selftest.sh

# UI snapshots + grid lint
tools/snap.sh
tools/grid-lint.sh
swift tools/check-layout.swift docs/screenshots/*-layout.json
```

The Swift package also runs the engine tests and exports presets on Linux. After changing the preset data, regenerate it with `swift run HuemanCatalog > desktop/catalog.json`.

### Windows and Linux

In a Python 3.12 virtual environment on Windows or Linux, run these commands from the project root.

```sh
python -m pip install -r desktop/requirements.txt
python -m unittest discover -s Tests/Desktop -v
python -m desktop --selftest
python -m desktop
```

### Build the packages

Use a Mac with Python 3.12+ and `uv`. The desktop builder checks wheel hashes. The Mac builder leaves the installed app in place. See [release-contract.json](release-contract.json) for signing and notarization requirements for stable distribution.

```sh
python3 tools/package-desktop.py windows-x64
python3 tools/package-desktop.py linux-x64
python3 tools/package-desktop.py linux-arm64
tools/package.sh
python3 tools/check-packages.py
(cd dist && shasum -a 256 -c SHA256SUMS)
```

After uploading a release, pin its verified `SHA256SUMS` digest in [Test desktop downloads](.github/workflows/desktop-downloads.yml) and run the workflow manually. It checks the public archives with the bundled runtimes on Windows x64 and Linux x64 and ARM64. The color tests run only on disposable GitHub-hosted desktops.

### Developer ID distribution on Mac

Run the release steps in a clean checkout. A local Developer ID Application certificate and Apple API credentials support the signed ZIP and disk image through `tools/package.sh --notarize`.

For [Apple-managed Developer ID signing](https://developer.apple.com/help/account/certificates/cloud-managed-certificates/), sign into Xcode with an authorized team. Set `DEVELOPMENT_TEAM` in your shell to the team ID. Xcode handles credentials and submits the app for [notarization](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution). This path distributes the Mac ZIP only.

```sh
python3 tools/package-xcode.py prepare
python3 tools/package-xcode.py submit

# After Apple accepts the submission
python3 tools/package-xcode.py export
# With the three desktop archives also in dist/
tools/release-manifest.sh --xcode
```

Export checks the signature, timestamp, hardened runtime, stapled ticket and Gatekeeper assessment again after extracting the ZIP. Keep the same checkout and archive through all three steps.

## Brand

Desert Sand `#F87060` · Dark Blue `#102542` · day-arc mark.

See the [brand kit](brand/) for guidelines and Creator Studio loops.

## Privacy

Filtering is local. Settings stay on your computer in a JSON file. Hueman has no cloud accounts or telemetry.

## License

Source-available — see [LICENSE](LICENSE). © Thoughtseed Private Limited.
