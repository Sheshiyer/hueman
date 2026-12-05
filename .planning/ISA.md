# Ideal State · Hueman Bar

## Goal

Bring Hueman Bar planning current and ship the latest app version ready and working: rework UI/upgrade/features/onboarding against the [daveebbelaar/bama](https://github.com/daveebbelaar/bama) base, folding in all brand, Creator Studio, and product work completed so far.

## Acceptance (done when)

1. **Planning current** — `.planning/` (ISA, STATE, ROADMAP, REQUIREMENTS, GOVERNOR-CHECKLIST, HANDOFF) reflects live streams, GH, brand, and films; no stale “M1 fan-out” / open #2 claims.
2. **Bama-aligned craft** — UI, settings, onboarding, and verify loops follow BAMA skill discipline (mac-design, design-system, layout-grid, build-and-verify, test-mac-app) without abandoning Hueman brand lock.
3. **Latest app installed & working** — `./build.sh` succeeds; `~/Applications/HuemanBar.app` or `dist/` runs; `tools/selftest.sh` exit 0; snap + grid-lint PASS after UI settles.
4. **Features + onboarding** — Day / Wind-down / Sleep first-run persists; Hueman accent default; no medical-claim copy; day-arc identity present.
5. **Brand folded in** — Provisional (or final) anchor, tokens, composites, Creator Studio M1/M2 assets referenced from planning; channels remain draft until URLs/notarize.
6. **Release path clear** — VERSION 2.0.0 path documented; notarize remains held only on credentials (GH #3), not on missing product work.

## Non-goals (this goal)

- Paid FAL/`bm` brand regen  
- Public channel publish / notarized App Store ship without credentials  
- Resuming Codex pattern thread `01a24080-…` (nested handoffs only)

## Evidence bases

| Claim | Where to look |
|---|---|
| Planning | `.planning/*`, `brand/13-streams-and-channels.md` |
| App green | selftest log, build exit, snaps under `docs/screenshots/` |
| Bama base | Local checkout or pinned notes under `.planning/BAMA-BASE.md` |
| Brand | `brand/02-brand-lock.md`, governor checklist §A–C |
