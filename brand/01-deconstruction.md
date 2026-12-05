# 01 · Deconstruction — Hueman Bar day-arc system

Written 4 Dec 2026; deepened same day after round-1 kit proved too thin.  
Sources: `01-philosophy-vs-results.md`, locked palette A, measured mark `04-identity/logo/hueman-mark.svg`, Amir 50 Design Prompts as **framework** (layout/prompt roles only).  
Not deconstructed from the concrete-botanical collage (`dir.13`).

Everything marked *reading* is open to correction.

## What is physically there (the mark)

ViewBox 128×128. Rounded square container `rx=28` filled Dark Blue `#102542`.

| Element | Geometry | Reads as |
|---|---|---|
| Container | Full square, soft corners | A display / a desk tile — not a shield |
| Arc track | Cubic `M24 88 C40 40, 88 40, 104 88`, stroke `#2A3F55`, width 10, round caps | The full day path: cool structure under everything |
| Active segment | Cubic `M52 48 C64 40, 80 44, 92 60`, stroke `#F87060`, width 10 | Wind-down (or whatever phase is live) — the only warm stroke |
| Phase dots | `(28,84)`, `(64,46)`, `(100,84)` — radii 5 / 6 / 5 | Day · Wind-down · Sleep; middle (apex) is larger and warm |

The warm stroke does **not** cover the whole arc. That is the brand: accent = active phase only. A full-warm arc would mean “always evening,” which is the uniform-light mistake again.

## Core idea and its tension

**Idea:** Outdoor days season people with changing colour; screens forgot and hold one noon forever. Hueman restores a personal day arc into the panel.

**Tension:** Uniform light (flat, always-on, one Kelvin forever) versus a personal day arc (cool → warm → dim on *your* hours).

**Second tension (system vs person):** The track is ruled, cool, impersonal. The active segment is warm and personal. Structure against hue — same split as “schedule settings” vs “how the evening feels.”

**Rival idea discarded as hero story:** Medical “protection” / blue-light fear. That fights technology; Hueman fights *uniformity*.

## Testing “personal day arc”

| Test | Result |
|---|---|
| Does geometry support it? | Yes. Full cool track + partial warm segment + three phase dots is a readable day without words. |
| Does product language support it? | Yes. Onboarding already names Day / Wind-down / Sleep; Theme accent is `hueman`. |
| Does philosophy support it? | Yes. Uniform light vs personal cycles is the locked problem (owner). |
| Swap test (another app’s name under it)? | Holds only if the **partial** warm segment stays. Full rainbow arcs or sun icons fail the test. |
| Scales to site / PH / films? | Yes: arc as hero device, phase strip as UI chrome, palette as paper/ink. |
| Where it strains? | Marketing that wants a “science seal”; shop/merch with no schedule metaphor; any claim that invents health outcomes. |

**Verdict:** the claim is **the arc that follows your hours**, not “better light” in the abstract. Uniformity is the antagonist.

## Rival readings the evidence supports

**Rival A: thermometer / Kelvin dial.** A rising warmth meter. Evidence for: the product literally drives display temperature. Evidence against: dials read as utilities and medical filters; they invite protection language. **Use:** Settings hardware metaphor only — never the brand hero.

**Rival B: sky gradient poster.** Full horizon wash cool→warm. Evidence for: outdoor-day honesty. Evidence against: gradients are easy to generate and tip into launch-page glow; they erase the three named phases. **Use:** soft fill *along* the arc stroke only; never a full-bleed sky hero as the mark.

**Rival C: menu-bar pill.** Three segments in a capsule. Evidence for: the app lives in the menu bar. Evidence against: looks like every status widget; fails swap test. **Use:** in-product control chrome; the mark stays the arc, not the pill.

None of A–C displace the working idea. Each explains one surface.

## Colour and material language

- Two locked hues: Desert Sand `#F87060` (evening plane / active phase) and Dark Blue `#102542` (night structure / cool day).
- Derived papers mix warm toward `#FBF7F1`. Derived darks scale from `#102542` — never `#000`.
- Materials before hues: sand = warm plaster / late sun on a desk; blue = dusk glass / slate panel. Flat matte. Print-like two-ink discipline even on screen.
- Soft phase gradient **only on the day-arc stroke**. No chrome, purple neon, glass hero, multi-stop rainbow.

Computed ramps and contrast live in `04-identity/` (see `CONTRAST.md`).

## Typography direction

- **App chrome:** system SF — non-negotiable for the Mac app.
- **Brand boards / site / films:** IBM Plex Sans (v1 free stand-in for Euclid/Cosmica daylight geometry). One geometric voice.
- **Not used:** Inter/Roboto as brand face; paper-edition italic-one-word-in-accent; monospace terminal as personality.

## Composition logic

- Horizontal or shallow day arc as the **spine** of boards and icon.
- Phase strip: three segments, one lit in Desert Sand.
- Generous negative space; Amir 2.1 bento gutters on kit boards only (structure, not botanical content).
- Product context = Mac menu bar + display warmth — never KPI dashboards.
- Off-centre warmth: cool field dominates; warm accent is a minority of the surface (matches “one phase active”).

Carry-over rules:

1. One warm accent region per composition (active phase).
2. Arc opens left→right (morning left / sleep right) unless a single icon crops the apex.
3. Labels exactly: Hueman Bar, Day, Wind-down, Sleep.
4. Frames stay flat; no floating glass cards in the hero.

## Signature device (precise)

**Day arc** — cool structural track + warm active segment + three phase dots (Day · Wind-down · Sleep).

Someone can describe it: “the screen’s colour follows your day.”

Not: shield, sun emoji, medical cross, living-wall cutout, full rainbow, Kelvin number as logo.

Rules that keep it a device:

- Warm stroke covers a **portion** of the track only.
- Apex / wind-down may own the larger dot when that phase is active.
- On idle / sleep boards, warm may sit on the rightmost third — never everywhere.
- Final mark is the SVG file; models only sketch stand-ins.

## Grid behaviour

- Mark module: 128 unit square; stroke weight ~10/128 ≈ 1:12.8 (near Harsh Truths 1:12 stroke discipline — keep hairlines related).
- Clear space: ≥1/8 of mark width on every side.
- Kit boards: 6-module bento, even gutters (Amir 2.1 structure).
- App: existing 4 pt `Space` grid.
- Identity / site: 12-column mental grid; hairlines only in derived line colours.

## What transfers, and what must not

| Transfers to every asset | Stays in the mark file only |
|---|---|
| Desert Sand + Dark Blue as warm/cool pair | Exact cubic path coordinates |
| Partial warm segment on a cool track | Rounded-rect container radius (icon chrome may differ) |
| Three named phases | Model-redrawn “arcs” as finals |
| Matte planes, outdoor-day honesty | Any botanical / concrete collage grammar |
| Accent = active phase only | Full-spectrum decorative gradients |

## Tobiadonadon default-looks check

| Look | Features shared | Verdict |
|---|---|---|
| Paper edition | 0–1 (no serif + italic accent word) | Clear |
| Launch page | 0 (no purple glow, no tilted glass phone) | Clear |
| Dashboard | 0 (no KPI sparklines) | Clear |
| Dark-dev tool | 1 (dark blue ground) — missing mono terminal clutter | OK if arc + warmth stay human |

**Signature move named:** day arc following personal hours.  
**Swap test:** cover the mark; palette + partial arc + phase names must still read Hueman.

## Prompt framework note

Amir’s 50 prompts supply *roles* (kit board, icons, poster, mockup, packaging). They do not supply Hueman’s materials. Dir.13 botanical living-logo remains a **rejected look**.
