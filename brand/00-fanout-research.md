# Hueman Bar — fan-out research (pre-build)

Date: 4 Dec 2026. Mode: Observe only. No images generated. No product rename. No release cut.

Principle in force: [Tobiadonadon — How to Make Claude Design Like a Real Studio](https://x.com/tobiadonadon_/status/2124269680122638822) as extracted in `~/.agents/skill-clusters/skills/brand-system-from-reference/references/default-looks-check.md` and Field Theory bookmark `2026-11-21-tobiadonadon-x-com-i-article-2123.md`.

Three checks on every direction and page:

1. Avoid the four default looks (paper edition, launch page, dashboard, dark dev tool). If a direction shares three features with one, go back to the idea.
2. Name one signature move someone would describe to a friend.
3. Run the swap test (cover the mark; if nothing feels off, the idea never landed).

Repo truth: `main` = `origin/main` @ `7733b03`, `VERSION` `1.2.0`. Untracked: `brand/`.

## Two streams → four nested sessions

```
Hueman Bar rebrand
├── Stream 1 — Marketing / visuals / branding
│   ├── Session A — Brand method + default-looks + Codex stills path
│   └── Session B — Icon, films, site motion stack
└── Stream 2 — Dev features / testing / onboarding / release
    ├── Session C — Cycle-tuned onboarding + theme touchpoints
    └── Session D — Version control + release pipeline
```

| Session | Agent | Verdict |
|---|---|---|
| A | [Brand method research](5bc8cf4a-7b9b-4606-b61e-686eb20b6951) | Stage 0 done. Stage 1+ blocked on one reference image. Codex logged in. |
| B | [Motion video research](81a3c3fb-18fd-4fe7-b013-939a0f54ead3) | Films are HyperFrames, not Remotion. Icon is Icon Composer, not `ios-icon-gen`. Motion waits on brand lock. |
| C | [Onboarding feature research](e72b6eac-2b6a-4b4f-ae18-68c85edf9033) | Hours already exist on `SavedFilterState`. First run never asks for them. Strip medical wording. |
| D | [Release version research](7abc98a8-7718-4569-a2f4-7a8203a14339) | Keep `1.3.0` if bundle id stays; `2.0.0` only if it changes. Tag `v1.2.0` is 8 commits behind HEAD. |

---

## Stream 1 — Marketing / visuals / branding

### Session A — Brand (Amir method + Tobiadonadon checks)

Skill spine: `brand-system-from-reference` → (order only) `brandmint` → later `stitch-design-taste` / `frontend-design-direction` for the site. Image engine: deferred `gpt-image-2` (`scripts/gen.sh`); `codex login status` is already ChatGPT-signed-in.

| Stage | Status |
|---|---|
| 0 `00-sources.md` | Done |
| 1 Deconstruction | **Blocked** — need owner reference image |
| 2 Brand lock | Blocked |
| 3 Foundation draft | Can draft from product copy with every claim labelled assumption |
| 4–9 Identity, prompts, anchor, guidelines, campaign, motion | Held until anchor approved |

Current product skews toward **dark launch / dark tool** (ember `#D96D1F`, dark site `#141218`, glass icon). No signature move is locked yet. Candidate: the day → wind-down → sleep warmth shift the app already runs.

First Codex round (after lock, ~8 images, two attempts each, no paid FAL/Higgsfield): deconstruction board, kit boards light+dark, direction study, icon study (concept only), site hero study, PH/share study, menu-bar-in-context study. Final mark and icon vectors are placed as files, never drawn by the model as final.

### Session B — Motion / icon / films

| Job | Skill / path | Note |
|---|---|---|
| Brand stills | `brand-system-from-reference` + `gpt-image-2` | After anchor |
| App icon | `Icon/AppIcon.icon` + `tools/icon_review.sh` + `tools/make_icon.sh` | Not `ios-icon-gen` |
| Onboarding + explainer films | `hyperframes` / `hyperframes-cli` (existing `promo/`) | Remotion optional for logo sting only |
| Film structure | `guide-to-product-video` | Why / outcome / how |
| Site reskin | `motionskin` + `motion-patterns` | Confirm motionskin repo path on this Mac |
| Beat planning | `campaign-video-script` (deferred uploads) | Optional; crowdfunding framing |

Avoid without owner approval: `higgsfield-*`, Blender `generate_*`, Remotion Lambda, ElevenLabs, `npx hyperframes publish`.

Pipeline after anchor: stills → redraw icon vectors → `snap.sh` → refresh promo/site/PH assets → HyperFrames rewrite + render → site reskin with reduced-motion still.

---

## Stream 2 — Dev / onboarding / release

### Session C — Onboarding + feature pipeline

Current first run (`OnboardingView.swift`): (1) Max/Gentle + presets, (2) live LUT cards, (3) login / menu bar / 20-20-20 / sounds / shortcuts. Finish forces Automatic. Schedule hours are **never asked**, yet already persist:

- `dayStartHour` 7.0, `nightStartHour` 19.0, `sleepStartHour` 23.0 (`Models.swift`)
- Automatic already evaluates them via `CircadianScheduler`
- Solar seed exists: `SolarScheduleEstimator.estimatedHours()` (no location permission)

Minimal change: first-run asks for three times (day start, wind-down, sleep) + optional “Use sun times,” preview warmth at wind-down, Finish. Move tier/presets/LUT/shortcuts out of the first run. No birth-date biorhythm.

Strip unless owner supplies wording: “medical-grade,” “Protecting Eyes,” “Circadian Protection Profile,” “melatonin protection,” “eye strain,” loose “PWM-free” as a hardware claim.

Verify path (from `CLAUDE.md`): stories → implement → `tools/selftest.sh` → `tools/snap.sh` → `tools/grid-lint.sh` + `check-layout.swift` → `./build.sh`.

Theme touchpoints: `Theme.swift` (`defaultID = "lumen"`), `DesignTokens.swift`, icon layers, every “LumenBar” string, URL scheme `lumenbar://`.

### Session D — Release / version control

| Item | Truth |
|---|---|
| Contract | `release-contract.json` → LumenBar, `com.thoughtseed.lumenbar`, notarized Developer ID |
| Verify | `swift test`, `selftest.sh`, `grid-lint.sh`, `check-layout.swift` |
| Package | `tools/package.sh --notarize` |
| Manifest | `tools/release-manifest.sh` → draft only, no auto-publish |
| Tag `v1.2.0` | Points at `b5249d8`, 8 commits behind `main` (site/launch materials) |

Version: **1.3.0** if bundle id stays; **2.0.0** only if bundle id / URL scheme change (fresh Application Support + TCC). Owner decides.

Branch cleanup (local archive tags only until owner approves remote deletes):

- Keep `origin/main` as the only working head
- Do not merge `wip/mini-2026-11` (Worker contradicts Pages)
- Archive-tag then drop local `mbp/build-sh-20261031`, `cursor/premium-ui-v2-homepage`
- Leave mini remote refs (push URL is read-only)

Owner gates before any push/tag/publish: rename scope (bundle id? domain? repo?), version number, notarization credentials, draft→published GH release, Cloudflare domain change, deleting `origin/wip/mini-2026-11`.

---

## Skill activation notes

| Skill | Status | Action before use |
|---|---|---|
| `brand-system-from-reference` | active | Read; already in use |
| `gpt-image-2` | deferred | Prefer path invoke; activate `media-gen` only if needed (pulls Higgsfield) |
| `hyperframes-cli` / `hyperframes` | active / Claude hub | Use existing promo stack |
| `guide-to-product-video` | active | Film structure |
| `motionskin` | active | Confirm external repo path |
| `onboarding-cro` | active | First-session focus |
| `native-macos-release` | active | Release contract |
| `github-release-manifest` | active | Draft manifest |
| `ai-video-director`, `campaign-video-script` | deferred | Read by path; avoid paid gen |

---

## Hard blockers before build or image gen

1. Owner supplies **one reference image** (mark, logo board, or liked logic image).
2. Owner confirms **surfaces** this round: app / icon / site / Product Hunt / films.
3. Owner picks **version path**: keep `com.thoughtseed.lumenbar` → 1.3.0, or change identity → 2.0.0.
4. Owner rules on **claim language** (strip vs replace).
5. Brand lock + approved anchor before Codex boards; motion and films after that.
6. No paid image/video service without per-run approval.

## Suggested start once unblocked

1. Stream 1 Session A: foundation draft (assumptions) + deconstruction from the reference.
2. Stream 2 Session C: write the onboarding story in `docs/STORIES.md` (can start in parallel; no visual lock required for the hour fields).
3. After owner picks the anchor board: Session B stills → icon → films; Session D only after both streams land on `main`.
