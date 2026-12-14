# Requirements

## Hueman 2.1.0

- [x] Preserve the Mac bundle and settings. Preview hours and warmth before applying changes.
- [x] Run the desktop previews on Windows x64 under Wine and Linux X11 on x64 and ARM64. Record the limitations of those checks.
- [x] Compare the desktop schedule against Swift. Test restoration on pause, quit and partial failure.
- [x] Validate five archives and generate `dist/SHA256SUMS`.
- [x] Sign the Mac app and DMG with Developer ID, notarize both and verify the published downloads.
- [x] Test the published Windows x64 and Linux X11 x64 and ARM64 packages on native runners. Verify the original colors return after pause and quit.
- [x] Promote passing packages without changing them. Disclose that tests used virtual displays.
- [ ] Follow up on physical monitors, including multiple displays and mixed calibration.

## Previous milestone · 5 December 2026

## App ready

- [x] `./build.sh` builds dist @ 2.0.0; installed to `~/Applications/HuemanBar.app` (2026-12-05)
- [x] Unit tests PASS (9)
- [x] `tools/selftest.sh` PASS 39 under `/tmp` APP_STORE
- [x] Full `tools/snap.sh` light+dark (sidebar + onboarding + settings)
- [x] `tools/grid-lint.sh` PASS
- [x] `swift tools/check-layout.swift docs/screenshots/*-layout.json` PASS

## Product

- [x] Onboarding persists day / wind-down / sleep hours into Automatic mode
- [x] Onboarding day-arc preview (partial warm Wind-down)
- [x] Brand tokens match lock; default accent Hueman Desert
- [x] Icon uses day-arc vectors
- [x] No medical-grade / melatonin / protects-eyes copy in Sources
- [x] UI labels Day / Wind-down / Sleep
- [x] Milestone 3 stories done in `docs/STORIES.md`

## Planning

- [x] ISA.md Goal + acceptance
- [x] GOVERNOR-CHECKLIST streams/channels
- [x] BAMA-BASE.md mapping
- [x] HANDOFF.json for governor/session pickup

## Release (held by design)

- [ ] Notarized HuemanBar-2.0.0.* — blocked only on Apple credentials (GH #3)
