# Hueman Bar — new repo and Temperance planning flow

Owner asked for a full break from the LumenBar public identity: new GitHub repo, planning project, issues, roadmap, Temperance/GSD flow. Carry forward **app code and build/test tooling only**; leave the old marketing site, Product Hunt kit, and Lumen naming behind.

This file is a plan. It does **not** create the remote until the owner confirms the names below.

## Owner gates (required before create)

1. GitHub owner/org and visibility: e.g. `Sheshiyer/hueman-bar`, public or private?
2. Local path: e.g. `~/Projects/thoughtseed/hueman-bar`?
3. Bundle id: keep `com.thoughtseed.lumenbar` (user data continues) or `com.thoughtseed.huemanbar` (clean break → version **2.0.0**)?
4. Domain: new host vs redirect from `lumenbar.thoughtseed.space`?
5. Brand: approve foundation draft + palette candidate + one reference image

## What to carry from lumen-bar

| Carry | Path |
|---|---|
| App + kit | `Sources/LumenBar/`, `Sources/LumenBarKit/` |
| Tests | `Tests/LumenBarKitTests/` |
| Package | `Package.swift`, `Info.plist.in`, `VERSION` (reset) |
| Build / verify | `build.sh`, `tools/*` that the app needs (`selftest`, `snap`, `grid-lint`, `check-layout`, `package`, icon tools) |
| Icon source shell | `Icon/` (rebuild layers under new brand) |
| Stories / brief | Rewrite under new name; keep structure of `docs/STORIES.md` |
| Design research | Optional: `docs/research/blue-light-filter-research.md` as history only |

## What not to carry as product truth

- `website/` MotionSites Lumen template as the brand
- `marketing/producthunt/` Lumen listing copy
- `promo/` films until rewritten under Hueman lock
- `release-contract.json` product/bundle/artifact names (rewrite)
- README download badges pointing at LumenBar-1.2.0.dmg

## Temperance + GSD project flow

After the empty repo exists and code is imported:

```text
1. thoughtseed cockpit / project pin (Temperance rail for the new path)
2. /gsd-new-project  →  .planning/PROJECT.md, REQUIREMENTS.md, ROADMAP.md, STATE.md, config.json
3. GitHub project board + milestones matching ROADMAP phases
4. Seed issues from requirements (one issue ↔ one verifiable outcome)
5. /gsd-plan-phase 1  → research → plan → execute waves
6. Brand stream (Phase 1) and Product stream (Phase 2) can fan out after Phase 0 import verifies build
```

### Proposed roadmap phases

| Phase | Outcome | Acceptance |
|---|---|---|
| 0 Import | New repo builds `./build.sh`, tests and selftest pass under temporary name | Exit 0 on test + selftest |
| 1 Brand lock | Reference → deconstruction → lock → Codex kit boards → owner picks anchor → icon vectors + style guide | Anchor approved; identity HTML opens from disk |
| 2 Onboarding + cycle | First run sets day / wind-down / sleep; Automatic uses those hours; claim language stripped | Story + selftest + snaps + grid PASS |
| 3 Theme pass | Accent/tokens/strings/icon match lock; no LumenBar user-facing strings | Snap light/dark reviewed |
| 4 Site + films | New site + HyperFrames onboarding/explainer from locked stills | Preview URL accepted |
| 5 Release | VERSION bumped; notarized artifacts; draft GH release; manifest held until publish | Contract verify commands PASS |

Cambium continuity: named phase chats under a Hueman governor; Temperance classifies; admit/pin before Execute waves.

### Suggested GitHub issue seeds (after ROADMAP)

- `brand`: supply reference; approve palette A/B/C; approve anchor
- `app`: rename modules/strings; cycle onboarding story
- `verify`: selftest coverage for schedule hours from onboarding
- `release`: contract rewrite; 1.3.0 vs 2.0.0 decision recorded
- `site`: new Pages project name/domain
- `films`: rewrite `promo` under Hueman lock

## Import recipe (when approved)

```bash
# sketch only — run after owner confirms names
mkdir -p ~/Projects/thoughtseed/hueman-bar
# copy allowlisted paths from lumen-bar
# git init && gh repo create …
# commit: "Import Hueman Bar app core from LumenBar 1.2.0"
# add .planning via gsd-new-project
```

Keep `lumen-bar` archived as the 1.2 line of record. Do not force-push or delete its `v1.2.0` release.
