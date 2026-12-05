# Hueman Bar — streams, channels, next fan-outs

How the brand/product work splits, and how to drive it with the Creator Studio loop proven in Codex thread [`01a24080-b746-7292-8fc9-a1e68bd37e10`](codex://threads/01a24080-b746-7292-8fc9-a1e68bd37e10) (Temperance → Phloem, seven stages, verified handoffs).

Thread artifacts:  
`~/.codex/visualizations/2026/12/04/01a24080-b746-7292-8fc9-a1e68bd37e10/creator-studio-phloem-sample/`  
Workflow: `~/.agents/skill-clusters/workflows/creator-studio-flow.md`

---

## Two maps (don’t conflate them)

| Map | What it is | Status for Hueman |
|---|---|---|
| **Brandmint / Meristem** | Strategy → identity → campaign stills → channel *copy* | Waves 1–5 + stage 8 stills **done** |
| **Creator Studio (nested hook chats)** | Intake → script → video → dub → distribution → morning brief → feedback | **M2 closed**; **M1 authorized fan-out**; pattern from Codex thread, not resumed there |
| **Governor board** | Cross-stream checklist | `.planning/GOVERNOR-CHECKLIST.md` |

Brandmint fills the shelves. Creator Studio ships loops off those shelves.

---

## Product streams (fan-out axes)

Independent workstreams. Each can take its own Codex/Phloem worker once the **anchor pick** is frozen (or explicitly “proceed on provisional”).

| Stream ID | Owns | Inputs already on disk | Next concrete job | Creator Studio stage(s) |
|---|---|---|---|---|
| **S1 Identity lock** | Final anchor, SVG mark, icon | `06-generated/` r1–r3, `04-identity/logo` | Owner pick paper vs ink kit; hand-place SVG on OG/PH | `loop-verification` then hold |
| **S2 App product** | Onboarding, theme, snaps, selftest | Sources/HuemanBar, `.planning/` | Phase 2–3 roadmap: cycle UX polish + `tools/snap.sh` | (app loop — not Creator Studio) |
| **S3 Film / motion** | M1–M4 shorts | `12-motion-brief.md`, round-2/3 stills | First Creator Studio production brief: *One noon → your hours* (M2) | `studio-intake` → `script-and-voice` → `video-and-sound` → (`global-dubbing` optional) → `distribution` |
| **S4 Site** | Landing / Astro later | `08`, `07-guidelines`, OG still | Hero composition from lock; no KPI strip | after S3 package or parallel draft |
| **S5 Distribution channels** | Email, X/LI, ads, PH | `09`, `10`, `11` | Fill URL tokens; PH gallery from `round-3/12` + real snaps | `distribution` (+ `morning-brief`) |
| **S6 Fan / feedback** | Inquiries, PH comments, replies | `10` reply templates | Wire `fan-intake` when first public comments exist | `fan-intake` → `morning-brief` → new brief |
| **S7 Release** | Notarize, GH 2.0.0 | `.local/RELEASE-HELD.md` | Held until S1+S2 green | verification only |

---

## Channel fan-out (inside S5)

These are **publish channels**, not strategy waves. Copy drafts exist; production still needs assets + URLs.

| Channel | Draft file | Asset dependency | Gate before spend/send |
|---|---|---|---|
| Email welcome / waitlist / launch | `09-email-sequences.md` | none (text) | `{{DOWNLOAD_URL}}`, install trigger |
| Organic social (14-day) | `10-social-content.md` | crops from r2/r3 | handle + link-in-bio |
| Paid ads | `11-ads-and-product-hunt.md` | `round-3/15`, poster | claim fence + budget |
| Product Hunt | same `11` | gallery `round-3/12` + app snaps | maker account + ship binary |
| Site / OG | `08` + `round-3/11` | SVG composite | anchor lock |

---

## Creator Studio loop mapped onto Hueman

Same seven stages as the sample *One Accent, One Action* run:

```
studio-intake
  → script-and-voice
  → video-and-sound
  → global-dubbing      (skip until you want ES/other)
  → distribution        (PH package, X post, email #1)
  → morning-brief       (fixture or real metrics)
  → feedback → new brief
```

**Hueman sample brief to run first (recommended):**  
*Uniform noon → your hours* — 8–10s vertical or 16:9 using ad still grammar from `round-3/15` + day-arc SVG. Locked lines only from `03d` / `08`. No health claims.

Pickup pattern from the thread:

```bash
cd ~/.agents/skill-clusters
node scripts/search-skills.mjs --workflow creator-studio \
  --new-brief /Users/witnessalchemist/Projects/thoughtseed/hueman-bar/brand/creator-studio/brief-m2-uniform-noon.json \
  --output /Users/witnessalchemist/Projects/thoughtseed/hueman-bar/brand/creator-studio/work.json
node scripts/search-skills.mjs --workflow creator-studio --pickup \
  --context /Users/witnessalchemist/Projects/thoughtseed/hueman-bar/brand/creator-studio/work.json
```

**Do not resume that Codex thread for Hueman production.**  
Handoff from the Cursor hook session as a **nested side chat** (Task worker) on this repo:

- Hook contract: `brand/creator-studio/HOOK-HANDOFF.md`
- Work binding: `brand/creator-studio/work.json`
- Pattern only: steal stage IDs + handoff JSON shape from the sample loop; keep artifacts under `brand/creator-studio/`

Parent admits each stage after the nested chat’s check lands, then spawns the next stage chat (`script-and-voice` → `video-and-sound` → `distribution`).

---

## Suggested fan-out order (next sessions)

1. **Gate** — Confirm anchor (paper `02` vs ink `round-2/06`) in one line.  
2. **Parallel A · S1** — SVG composites on `round-3/11` and `12`.  
3. **Parallel B · S3** — Creator Studio M2 brief through Phloem (this Codex thread).  
4. **Parallel C · S2** — App snap/grid verify if UI moved.  
5. **Then S5** — PH + email tokens once download URL exists.  
6. **S6/S7** — after first public surface.

Do **not** fan more Brandmint strategy docs; shelves are full. Fan **production loops** with handoffs.

---

## What “done” looks like for the next loop

- `brand/creator-studio/work.json` with stage handoffs  
- One checked film (M2) + package proof  
- Distribution draft pointing at real `09`/`11` copy  
- `last-verified-handoff.json` so `--pickup` can open the follow-up (e.g. M1 arc advance or light-background check, same as the thread’s second run)

### M2 status (4 Dec 2026)

**Closed** via nested side chats from the Cursor hook session (not Codex resume).  
Artifacts: `03-video/media/m2-uniform-noon-preview.mp4`, `05-distribution/`, `06-brief/` (fixture), `07-feedback/`, `last-verified-handoff.json`.  
**Follow-up candidate (held):** M1 arc-advance film — start only when owner authorizes a new brief.
