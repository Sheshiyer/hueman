<div align="center">
  <img src="Resources/AppIcon-preview.png" width="128" height="128" alt="Hueman">
  <h1>Hueman</h1>
  <p><strong>Screens run long. Eyes shouldn’t have to.</strong></p>
  <p>A quiet Mac menu-bar app that softens harsh screen light across your day so 12-hour stretches feel easier on your eyes.</p>
  <p>
    <a href="https://github.com/Sheshiyer/hueman/releases"><img alt="Release" src="https://img.shields.io/github/v/release/Sheshiyer/hueman?include_prereleases&label=release&color=F87060"></a>
    <img alt="macOS 26+" src="https://img.shields.io/badge/macOS-26%2B-102542?logo=apple&logoColor=white">
    <img alt="Swift 6.2" src="https://img.shields.io/badge/Swift-6.2-F05138?logo=swift&logoColor=white">
    <img alt="SwiftUI" src="https://img.shields.io/badge/UI-SwiftUI-black">
    <img alt="License" src="https://img.shields.io/badge/license-Source%20Available-0A84FF">
    <a href="https://github.com/Sheshiyer/hueman/stargazers"><img alt="Stars" src="https://img.shields.io/github/stars/Sheshiyer/hueman?style=social"></a>
  </p>
</div>

## Why

Most of us live under screens for twelve hours or more. The light stays harsh and noon-bright long after the day should ease. Hueman warms and softens that light along the hours you set — day, wind-down, sleep — so long stretches feel easier on your eyes.

- Offline. No account.
- Settings stay on your Mac (Application Support JSON).
- No location permission, analytics, or network for filtering.

## Features

| | |
|---|---|
| **Day arc** | Automatic Day → Wind-down → Sleep along hours you set (or sun-seeded estimates) |
| **Curves** | Max or Gentle kelvin/brightness curves |
| **Presets** | Eleven looks, including inverted and e-ink styles |
| **Per display** | Independent look per monitor |
| **Eye rest** | Optional 20-20-20 look-away reminder |
| **Native** | System SwiftUI chrome, menu bar + keyboard shortcuts |

## Install

### From source (Apple silicon)

```bash
./build.sh --open
```

Installs a signed `HuemanBar.app` to `./dist/` and `~/Applications` (binary name kept for continuity; the app displays as **Hueman**).

### Release package

Notarized `HuemanBar-2.0.0.zip` / `.dmg` ship when Apple credentials are available — see [Releases](https://github.com/Sheshiyer/hueman/releases) when published.

| | |
|---|---|
| **Version** | `2.0.0` ([`VERSION`](VERSION)) |
| **Bundle ID** | `com.thoughtseed.huemanbar` |
| **URL scheme** | `huemanbar://` |
| **Minimum** | macOS 26 · Apple silicon |
| **Signing** | Developer ID + hardened runtime (release) |

## First run

1. Set day start, wind-down, and sleep (or approximate sun times from your time zone).
2. Choose Max or Gentle curve and a starting preset.
3. Optional login item, menu-bar readout, and look-away reminder.

## Screenshots

Light and dark captures for every sidebar page and Settings tab live in [`docs/screenshots/`](docs/screenshots/).

<p align="center">
  <img src="docs/screenshots/presets-light.png" width="48%" alt="Presets (light)">
  <img src="docs/screenshots/schedule-dark.png" width="48%" alt="Schedule (dark)">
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

Requires Xcode / Swift 6.2. Package layout: `Sources/HuemanBar` (app), `Sources/HuemanBarKit` (engine, no SwiftUI), `Tests/HuemanBarKitTests`.

## Brand

Desert Sand `#F87060` · Dark Blue `#102542` · day-arc mark.

Full kit, guidelines, and Creator Studio loops: [`brand/`](brand/).

## Privacy

Filtering is local. No cloud accounts, no telemetry. Comfort language only — no medical or clinical claims.

## License

Source-available — see [LICENSE](LICENSE). © Thoughtseed Private Limited.
