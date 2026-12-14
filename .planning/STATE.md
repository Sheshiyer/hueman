# State

## 14 December 2026 · Hueman 2.1.0 stable on all three platforms

The [Windows x64, Linux x64 and Linux ARM64 downloads](https://github.com/Sheshiyer/hueman/actions/runs/49224846078) passed on their native architectures. The launchers, controls and all nine presets on both curves worked. Pausing and quitting restored the initial color tables exactly. These checks used virtual displays. Physical monitors remain unverified on Windows and Linux. The Windows package is unsigned and Linux requires X11 with RandR.

The stable promotion preserved the existing six assets, their checksums and the tag. The [source checks](https://github.com/Sheshiyer/hueman/actions/runs/49224330279) passed at the tagged commit.

## 14 December 2026 · Mac 2.1.0 released

[Hueman 2.1.0](https://github.com/Sheshiyer/hueman/releases/tag/v2.1.0) is the latest stable release for Apple silicon on macOS 26 or later. The tag points to the redesigned app at abe1acf4da63. [2.1.0-rc.1](https://github.com/Sheshiyer/hueman/releases/tag/v2.1.0-rc.1) preserves the original six assets and their digests.

The existing Developer ID identity signed the app and disk image. Apple accepted both submissions with zero issues. Both carry stapled tickets. Gatekeeper accepted the downloaded DMG and both copies of the app. The app in the ZIP matched the one on the disk image. All five public packages matched SHA256SUMS.

The subsequent Windows and Linux promotion is recorded above. No changes were made to LumenBar.

## 13 December 2026 · Hueman 2.1.0

The [archived GitHub prerelease](https://github.com/Sheshiyer/hueman/releases/tag/v2.1.0-rc.1) has five packages and a checksum file. See `CHANGELOG.md` for test results and `desktop/README.md` for supported desktops.

Before stable distribution, verify color changes on physical Windows and Linux displays and complete Mac signing and notarization. The GitHub items below reflect the previous handoff.

## Previous milestone · 5 December 2026

Bring Hueman Bar planning current and ship the latest app version ready and working: rework UI/upgrade/features/onboarding against the daveebbelaar/bama base, folding in all brand, Creator Studio, and product work completed so far.

Completed locally.

### Previous evidence

| Area | Status |
|---|---|
| Planning ledger | ISA / STATE / ROADMAP / REQUIREMENTS / HANDOFF / GOVERNOR / BAMA-BASE current |
| Milestone 3 stories | S-UI-010/011/012 + S-FEAT-001 + S-ONB-001 done |
| App 2.0.0 | Display name **Hueman**; tagline locked; day-arc icon; pushed `cd3a92d` → `Sheshiyer/hueman` |
| Selftest | PASS 39 |
| Full snaps | 10 light (+ dark) pages/settings; grid-lint PASS; layout PASS |
| Brand / films | Lock + composites + Creator Studio M1/M2 closed |
| GH #1 anchor | Open — provisional working authority (allowed) |
| GH #2 onboarding | Closed |
| GH #3 notarize | Held on credentials only (allowed) |

## Human leftovers (non-blocking for this goal)

Final paper-vs-ink anchor word · notarize credentials · channel URL publish · optional site
