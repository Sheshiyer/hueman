## Hueman 2.1.0 · 13 December 2026

**[GitHub prerelease](https://github.com/Sheshiyer/hueman/releases/tag/v2.1.0)** for Mac, Windows x64 and Linux X11. Existing Mac users keep their settings. The app does not import LumenBar preferences.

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

The Windows archive is unsigned. The Mac app is ad hoc signed and macOS may block it. Developer ID signing and notarization remain pending for stable distribution. Compare your download with the [published SHA-256 checksums](https://github.com/Sheshiyer/hueman/releases/download/v2.1.0/SHA256SUMS).
