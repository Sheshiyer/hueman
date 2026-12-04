# Hueman Bar — stage 0, sources read

Date: 4 Dec 2026. Method: brand-system-from-reference (Amir Mušić: reference → deconstruction → anchor → guidelines → brand lock → assets). No images generated. No brand variables locked.

## What this product is today

LumenBar 1.2.0, a native macOS menu-bar app. It warms the screen from day to night to sleep, keeps a look per display, offers eleven presets in a stronger and a softer curve, reminds you to look away, and stores settings on the Mac. Official site: https://lumenbar.thoughtseed.space. Repo head that matches the release: `origin/main` at `7733b03`. Version file: `1.2.0`.

Working name for the rebrand, taken from the request and still provisional: **Hueman Bar**. One line, provisional: a Mac menu-bar app that shifts screen warmth through a day the person sets in a short first-run setup.

## Read

| Source | What it supplied |
|---|---|
| `~/.agents/skill-clusters/skills/brand-system-from-reference/SKILL.md` | Stage order, gates, and the rule that a reference image is required before deconstruction |
| `references/sources.md` | Where the method and the prompt vault live |
| `references/brand-lock-template.md` | Lock table shape. Not filled |
| `README.md`, `docs/BRIEF.md`, `docs/STORIES.md` | Product jobs and current voice |
| `Sources/LumenBar/OnboardingView.swift` | Current 3-step first run |
| `Sources/LumenBarKit/LumenEngine.swift`, `SolarSchedule.swift` | Day, night, and sleep curves; sunrise and sunset estimated from the time zone |
| `release-contract.json`, `VERSION` | Shipped identity: LumenBar, `com.thoughtseed.lumenbar`, 1.2.0 |
| `website/README.md` | Live site is static Cloudflare Pages, not a Worker |
| Git history on `origin/main`, `wip/mini-2026-11`, `mbp/build-sh-20261031`, `cursor/premium-ui-v2-homepage`, `mini/lumenbar-pages-fix`, `mini/main` | Branch review below |

## Unavailable

| Input | Status |
|---|---|
| One reference image (logo board, mark, or an image whose logic to follow) | Missing. Deconstruction does not start until the owner supplies it |
| Decided colours, mark, or type | None supplied. All provisional |
| Surfaces to brand (app, icon, site, Product Hunt, films) | Not confirmed |
| Owner corrections to voice | Not yet. Current onboarding copy is a source, not a lock |
| Vault prompt files and the Harsh Truths worked example | Named by the skill. Not opened this pass. Needed at the prompt-set stage |
| Codex image generation | Not started. The skill forbids assets before an approved anchor |

## Branch review

The working tree had no uncommitted product files. This repo has one worktree. `origin/main` is GitHub’s default head and already contains the useful work from the other branches.

| Branch | Unique work | Decision |
|---|---|---|
| `origin/main` | Shipped 1.2.0 app, films, Product Hunt kit, and the Pages site | Keep as the working head |
| `wip/mini-2026-11` | Same site plus `website/src/index.js`, a Worker. Listing and install-path edits already exist on `origin/main` | Do not merge. The Worker contradicts the Pages commit |
| `mbp/build-sh-20261031` | October `build.sh` install path | Already present on `origin/main` |
| `cursor/premium-ui-v2-homepage` | Premium presets homepage | Already an ancestor of `origin/main` |
| `mini/lumenbar-pages-fix` | Same commits as `origin/main` | Nothing to merge |
| `mini/main` | Stops at the earlier site commit `0c552cb` | Behind `origin/main`. Mini’s push URL is read-only |

## Copy that the method will not carry forward

The skill allows no health, protection, or benefit claim unless the owner supplies substantiated wording. These lines in the current app are sources only:

- “Stronger medical-grade curve”
- “Finish & Start Protecting Eyes”
- “Circadian Protection Profile”

A personal cycle in onboarding means three times the person chooses: day starts, wind-down, sleep. The app already interpolates day, night, and sleep colour and brightness. Birth-date biorhythm scores are not in the app and are not part of this draft.

## Added later 4 Dec 2026

Vault Design library opened in place. FT sync via Zen Firefox: 1 new bookmark, 552 indexed. Written: `01-philosophy-vs-results.md`, `02-brand-lock.md`, `03-foundation-draft.md`, `NEW-REPO-PLAN.md`. Preferred draft palette: Desert Sand + Dark Blue. Branding-first surfaces: icon, style guide, typography. New GH repo planned, not created.

## Brand pass (executing)

- Palette A locked by owner: `#F87060` / `#102542`
- Framework: Amir 50 Design Prompts [2019073081881293302](https://x.com/AmirMushich/status/2019073081881293302) — flow + catalog, not botanical look
- Botanical dir.13 rejected as Hueman materials
- Deconstruction from philosophy + palette (no single photo exemplar required once philosophy locked)
