# M1 preview · draft release package

**Work:** `hueman-m1-arc-advance` · `brief-r1`  
**Stage:** distribution (draft)  
**Status:** Not published · no upload · no paid spend · owner review only

---

## What ships in this package

| Item | Role | Locator |
|---|---|---|
| **Hero video** | 8s square organic/preview clip; burned captions; silent | `../03-video/media/m1-arc-advance-preview.mp4` |
| **Poster / still** | Beat 3 entry (~4.0s); mid-roll default-looks swap | `../03-video/media/m1-swap-test-4s.png` |
| **Alt poster** | Source direction study | `../../06-generated/round-2/07-direction-study-a.png` |
| **Captions** | Full on-screen copy (also burned in MP4) | See § Captions below |
| **X post** | Single post + optional thread beat | `social-x.md` |
| **Product Hunt** | Gallery motion slot (draft) | See § Product Hunt below |
| **Email one-liner** | Launch-week subject/preview seed | See § Email below |

**URL placeholders (do not publish until replaced):**

- `{{DOWNLOAD_URL}}` — signed Mac build or release page  
- `{{SITE_URL}}` — landing / how-it-works  
- `{{PH_URL}}` — Product Hunt listing when live  

---

## Video spec (observed)

- Container: MP4 · H.264  
- Resolution: 1080×1080 · ~30 fps  
- Duration: ~8.02 s  
- Audio: silent stereo AAC (null)  
- Policy: captions-first; no VO; global-dubbing skipped  

**Internal absolute path (tools only):**  
`/Users/witnessalchemist/Projects/thoughtseed/hueman-bar/brand/creator-studio/m1/03-video/media/m1-arc-advance-preview.mp4`

Before any public post: host MP4 or attach natively on X; do not leak local paths in published copy.

---

## Captions text (locked lines only)

| Beat | Time | Caption |
|---|---|---|
| 1 | 0.0–2.0 s | Cool through the day. |
| 2 | 2.0–4.0 s | Warm through wind-down. |
| 3 | 4.0–6.0 s | Dim for sleep. |
| 4 | 6.0–8.0 s | Set your hours. Hueman follows them. |

**On-screen accents (in picture):** Beats 1–3 phase labels **Day**, **Wind-down**, **Sleep**; beat 4 **Hueman Bar** + mark composite.

---

## Channel drafts

### X

Draft in `social-x.md`. Attach `m1-arc-advance-preview.mp4` (or hosted equivalent). CTA: `{{SITE_URL}}` or `{{DOWNLOAD_URL}}` per ship state.

### Product Hunt gallery (if usable)

Insert as **motion slot** after hero still — e.g. position 3 (*Mechanism / day arc*).

**Caption draft:**

> **Day arc in eight seconds** — Desert Sand follows Day, then Wind-down, then Sleep on direction study 07. Silent captions; no medical pitch.  
> Alt: Partial arc advances through three phases; mark composited from SVG, not generated in-frame.

### Email one-liner (launch week seed)

> **Preview:** Colour follows the hour — Day, Wind-down, Sleep.  
> **One-liner for body lead-in:** Eight seconds on how the arc moves through your phases. Watch the preview, then install when ready: `{{DOWNLOAD_URL}}`

---

## Claim fence (distribution)

- Mechanism: **Day / Wind-down / Sleep** on displays; warmth moves along the arc.  
- No melatonin, eye protection, sleep quality, medical, or “wellness” outcomes.  
- No paid boost until owner locks anchor + claim language (`WAVE-MAP.md`).

---

## Pre-publish checklist (owner)

- [ ] Replace `{{DOWNLOAD_URL}}`, `{{SITE_URL}}`, `{{PH_URL}}`  
- [ ] Hook scan against `03d-voice-and-tone.md` reject list  
- [ ] Video hosted or attached; poster crop 1:1 safe  
- [ ] Explicit sign-off: draft → scheduled organic only  

---

## Lineage

| Stage | Artifact |
|---|---|
| Script | `../02-script/output.json` |
| Video | `../03-video/output.json` |
| This package | `output.json`, `handoff.json` |