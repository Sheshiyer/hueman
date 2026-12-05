# Requirements

Tied to ISA Goal (2026-12-05). **Met** for this goal wave.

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
