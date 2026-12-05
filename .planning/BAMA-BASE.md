# BAMA base · Hueman mapping

**Upstream:** [daveebbelaar/bama](https://github.com/daveebbelaar/bama) — Build Any Mac App (Swift/SwiftUI skills; macOS 26+; Swift 6.2).  
**Hueman already is a BAMA-shaped package** (Package.swift, `build.sh`, snap/selftest, CLAUDE.md skill list). This goal upgrades craft and planning against that base — not a greenfield `new-mac-app`.

## Skills we use for the rework

| Stage | BAMA skill | Hueman use |
|---|---|---|
| Router | `bama` | Pick next skill from backlog |
| Design | `mac-design`, `design-system`, `layout-grid`, `ux-design` | UI upgrade under Hueman lock (Desert Sand / Dark Blue; system chrome) |
| Code | `swift-swiftui`, `os-integrations` | Features + menu bar + onboarding |
| Ship | `build-and-verify`, `test-mac-app`, `improve-loop` | build → selftest → snap → grid-lint → commit |
| Stories | `user-stories` / `improve-loop` | Refresh `docs/STORIES.md` milestones |

## Already aligned

- Swift package + no Xcode project  
- `tools/snap.sh`, `tools/selftest.sh`, `tools/grid-lint.sh`  
- Settings tabs, `.noInitialFocus()`, 4 pt `Space` grid  
- In-app SelfTest  

## Gaps this goal closes

1. Planning ledger (ISA/STATE/HANDOFF) stale vs brand/films/GH  
2. `~/Applications/HuemanBar.app` missing while `dist/` has 2.0.0 — need `./build.sh` install  
3. Phase 3 snaps/grid after UI settle  
4. Onboarding + feature polish vs brand voice (no medical copy)  
5. Optional: install/link latest BAMA skills via `npx skills@latest add daveebbelaar/bama` if local plugin stale  

## Do not

- Replace Hueman identity with a generic BAMA template look  
- Run paid image APIs  
- Notarize without credentials  
