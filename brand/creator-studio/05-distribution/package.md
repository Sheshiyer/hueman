# M2 preview · draft release package

**Work:** `hueman-m2-uniform-noon` · `brief-r1`  
**Stage:** distribution (draft)  
**Status:** Not published · no upload · no paid spend · owner review only

---

## What ships in this package

| Item | Role | Locator |
|---|---|---|
| **Hero video** | 10s square organic/preview clip; burned captions; silent | `../03-video/media/m2-uniform-noon-preview.mp4` |
| **Poster / still** | Beat 3 entry (~5.0s); mid-roll default-looks swap | `../03-video/media/m2-swap-test-5s.png` |
| **Alt poster** | Source antagonist still (uniform noon) | `../../06-generated/round-3/15-ad-still-uniform-noon.png` |
| **Captions** | Full on-screen copy (also burned in MP4) | See § Captions below |
| **X post** | Single post + optional thread beat | `social-x.md` |
| **Product Hunt** | Gallery caption slot for motion (draft) | See § Product Hunt below |
| **Email one-liner** | Launch-week subject/preview seed | See § Email below |

**URL placeholders (do not publish until replaced):**

- `{{DOWNLOAD_URL}}` — signed Mac build or release page  
- `{{SITE_URL}}` — landing / how-it-works  
- `{{PH_URL}}` — Product Hunt listing when live  

---

## Video spec (observed)

- Container: MP4 · H.264  
- Resolution: 1080×1080 · ~30 fps  
- Duration: ~10.02 s  
- Audio: silent stereo AAC (null)  
- Policy: captions-first; no VO; global-dubbing skipped  

**Internal absolute path (tools only):**  
`/Users/witnessalchemist/Projects/thoughtseed/hueman-bar/brand/creator-studio/03-video/media/m2-uniform-noon-preview.mp4`

Before any public post: host MP4 or attach natively on X; do not leak local paths in published copy.

---

## Captions text (locked lines only)

| Beat | Time | Caption |
|---|---|---|
| 1 | 0.0–2.5 s | Your day has colours. Your screen forgot. |
| 2 | 2.5–5.0 s | The panel stays noon while the room goes dark. |
| 3 | 5.0–7.5 s | Cool through the day. Warm through wind-down. Dim for sleep. |
| 4 | 7.5–10.0 s | Set your hours. Every monitor. Your hours. |

**On-screen accents (in picture, not separate SRT):** Beat 2 may show “Uniform light”; beat 3 “Your hours”; beat 4 “Hueman Bar” + mark composite.

---

## Channel drafts

### X

Draft in `social-x.md`. Attach `m2-uniform-noon-preview.mp4` (or hosted equivalent). CTA: `{{SITE_URL}}` or `{{DOWNLOAD_URL}}` per ship state.

### Product Hunt gallery (if usable)

Insert as **motion slot** after hero still — e.g. position 2 (*Problem / uniform light*) or optional 8th tile before close.

**Caption draft:**

> **Uniform light → your arc** — 10s preview: room dims, panel stays noon, then Day · Wind-down · Sleep on your schedule. Silent captions; no medical pitch.  
> Alt: Partial day arc with Desert Sand on Wind-down; uniform noon antagonist opens the clip.

Listing body unchanged from `11-ads-and-product-hunt.md` until owner locks anchor and `{{DOWNLOAD_URL}}`.

### Email one-liner (launch week seed)

For subject/preview or hero line in *Launch — Ship note* (`09-email-sequences.md` §3.1):

> **Preview:** Menu bar. Day arc. Offline. Every display.  
> **One-liner for body lead-in:** Ten seconds of uniform light named — then your hours on every monitor. Watch the preview, then install when ready: `{{DOWNLOAD_URL}}`

---

## Claim fence (distribution)

- Antagonist: **uniform light**; mechanism: **Day / Wind-down / Sleep** on displays.  
- No melatonin, eye protection, sleep quality, medical, or “wellness” outcomes.  
- No paid boost until owner locks anchor + claim language (`WAVE-MAP.md`).

---

## Pre-publish checklist (owner)

- [ ] Replace `{{DOWNLOAD_URL}}`, `{{SITE_URL}}`, `{{PH_URL}}`  
- [ ] Hook scan against `03d-voice-and-tone.md` reject list  
- [ ] Video hosted or attached; poster crop 1:1 safe  
- [ ] PH gallery order agreed; screenshots §3–6 still assumptions until in-app assets exist  
- [ ] Explicit sign-off: draft → scheduled organic only  

---

## Lineage

| Stage | Artifact |
|---|---|
| Script | `../02-script/output.json` |
| Video | `../03-video/output.json` |
| This package | `output.json`, `handoff.json` |