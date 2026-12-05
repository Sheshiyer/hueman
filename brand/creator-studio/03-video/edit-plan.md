# M2 edit plan · uniform noon → your hours

**Work:** `hueman-m2-uniform-noon` · **revision:** `brief-r1`  
**Output:** `media/m2-uniform-noon-preview.mp4` · **1080×1080** · **10.0s** · **silence + burned captions**  
**Script source:** `../02-script/script.md` · `../02-script/output.json`

## Master assets

| Role | Path |
| --- | --- |
| Antagonist / resolution still | `brand/06-generated/round-3/15-ad-still-uniform-noon.png` (1254×1254) |
| Mark (composite only) | `brand/04-identity/logo/hueman-mark.svg` |
| Partial arc overlay (SVG → PNG) | `media/build-arc.svg` → rasterized in build |
| Local render | `render-preview.sh` |

## Shot list (4 beats × 2.5s)

| Beat | t0–t1 | Shot ID | Base plate | Motion / grade | On-screen (hero) | Caption band (burn-in) |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 0.0–2.5 | `noon-left-hold` | Left half of still **15**, scaled to 1080×1080 | Static hold; flat matte | Your day has colours. / Your screen forgot. | Your day has colours. Your screen forgot. |
| 2 | 2.5–5.0 | `room-dim-panel-hold` | Same left crop | `modulate 82%` brightness on plate (room reads darker; panel geometry unchanged) | Uniform light | The panel stays noon while the room goes dark. |
| 3 | 5.0–7.5 | `partial-arc-blend` | 35% blend left-dim → right half | Ease implied by single hero frame; partial arc overlay (Day · Wind-down · Sleep); **Desert Sand** on Wind-down segment + label only | Your hours | Cool through the day. Warm through wind-down. Dim for sleep. |
| 4 | 7.5–10.0 | `wind-down-lockup` | Right half warm plane | Static; **hueman-mark.svg** NE corner tile; Dark Blue bottom structure band | Hueman Bar | Set your hours. Every monitor. Your hours. |

**Swap / default-looks test:** `media/m2-swap-test-5s.png` — first frame of beat 3 (t ≈ 5.0s), blend + partial arc; use for mid-roll still substitution checks.

## Composite steps

1. **Crop halves** — ImageMagick `crop 627×1254` from square still; `resize 1080×1080!`.
2. **Grade beat 2** — duplicate left → `left-dim.png` (`-modulate 82,100,100`).
3. **Arc** — `rsvg-convert` on `media/build-arc.svg` (track `#2A3F55`, active stroke `#F87060`, labels Day / Wind-down / Sleep).
4. **Mark** — `rsvg-convert -w 140` on `hueman-mark.svg`; overlay on beat 4 only (never baked into beats 1–3).
5. **Type** — Helvetica Neue system stand-in for IBM Plex Sans (brand lock); Dark Blue caption bars `#102542`, paper text `#FBF7F1`, accent `#F87060` on Wind-down label only.
6. **Encode** — four `2.5s` H.264 segments (`libx264`, CRF 20) from still frames; `anullsrc` + AAC for silent stereo bed; concat → `media/m2-uniform-noon-preview.mp4`.

## Caption / audio policy

- **VO:** none (silence preferred per script).
- **Captions:** script lines only; burned into bottom 120px band — not separate SRT for this preview.
- **Forbidden:** health lexicon, purple glow, particles, glass hero, full Day→Sleep arc (partial arc only; Wind-down active).

## Verify

- FFprobe: **1080×1080**, **~10.02s**, H.264 + AAC.
- Duration matches script sum **10.0s** (±1 frame).
- Desert Sand appears only on Wind-down arc segment and label in beat 3.
- Mark appears only in beat 4.