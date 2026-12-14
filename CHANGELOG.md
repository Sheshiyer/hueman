## Hueman 2.1.0 · 14 December 2026

[**Stable for Mac**](https://github.com/Sheshiyer/hueman/releases/tag/v2.1.0) on Apple silicon and macOS 26 or later. Windows x64 and Linux X11 x64 and ARM64 are previews.

The Mac app and disk image passed Apple notarization. Both carry Developer ID signatures and stapled tickets. Gatekeeper accepted the app from the ZIP and the mounted disk image. The two copies matched file for file. [SHA-256 checksums](https://github.com/Sheshiyer/hueman/releases/download/v2.1.0/SHA256SUMS) cover all five packages.

The signed app passed 52 self-checks. The Swift engine passed 11 tests and all 26 layout checks passed. [Windows and Linux checks](https://github.com/Sheshiyer/hueman/actions/runs/49206460665) covered virtual displays. Physical monitor testing remains open.

### Interface and onboarding

The [original preview](https://github.com/Sheshiyer/hueman/releases/tag/v2.1.0-rc.1) preserves the 13 December downloads and checksums.

- The Mac window and menu bar show the current phase over a lakeside scene. Both offer brightness, temperature, preset selection and timed pauses.
- A 24-hour chart separates warmth and brightness. Leaving Schedule restores the current time after a preview.
- Timed pauses remember Manual settings across restarts. The overlay switch stays saved. A break you start yourself finishes even when reminders are off.
- Pick an installed Mac app to pause filtering while it’s in front. Diagnostics shows gamma curves, connected displays and the latest update.
- Welcome on Mac, Windows and Linux previews Day, Wind-down and Sleep without changing the display. The Windows and Linux previews use the same landscapes and retain the portable runtime.

## Hueman 2.1.0-rc.1 · 13 December 2026

**[Archived preview](https://github.com/Sheshiyer/hueman/releases/tag/v2.1.0-rc.1)** for Mac, Windows x64 and Linux X11. Existing Mac users keep their settings. The app does not import LumenBar preferences.

### Welcome

Set Day, Wind-down and optional Sleep hours, preview the light, then review your choices. The preview stays inside the window until you save. Back keeps your edits. Start Paused leaves filtering off. Replaying the welcome lets you cancel without overwriting your preferences.

### Across desktops

- The Windows x64 and Linux X11 x64/ARM64 previews include their own runtime. Use **Hueman.cmd** on Windows and **./Hueman** on Linux.
- Pick one of nine looks and a Max or Gentle curve for all displays. Change warmth and brightness by hand, set a timed pause or enable look-away reminders.
- Pausing or quitting restores the previous display colors. If another app has taken over, Hueman leaves the newer calibration in place.
- The [desktop guide](desktop/README.md) covers X11 dependencies, unsupported Wayland sessions and a read-only display check. The Mac edition retains its eleven looks and independent display controls.

### Mac fixes

- Sleep can start after midnight. Conflicting phase times are flagged before saving. Time zone estimates now fit the controls.
- Setup waits for a successful save before applying a look. Failed display updates identify the affected monitor.
- Packaging leaves the installed application alone. Automated snapshots and self-tests require a temporary store.

### Verification and distribution

The Swift engine passed 11 tests on macOS and Linux. Mac self-test passed 46 checks and all 24 light and dark layouts passed. The desktop schedule matched Swift at 1,728 sample points. The 16 desktop tests ran across Mac and Linux, with Swift parity on Mac and the RandR round trip inside Xvfb.

Both Linux archives passed virtual X11 display checks. The Windows archive passed setup and pause checks under Wine with a simulated display. Before a stable release, verify color changes and restoration on physical Windows and Linux monitors, including multi-monitor setups.

The original Windows archive was unsigned. The Mac preview used an ad hoc signature. [Original checksums](https://github.com/Sheshiyer/hueman/releases/download/v2.1.0-rc.1/SHA256SUMS) apply only to these archived downloads.
