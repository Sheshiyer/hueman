# Hueman Bar — foundation draft (assumptions marked)

Owner corrects this before anything is locked. Stage 3 of brand-system-from-reference. Vault source: `…/twc-vault/03-Resources/Design/`.

## One line

**Hueman Bar** — a Mac menu-bar app that puts your day, wind-down, and sleep back into the colour of your screen.  
*(assumption: name stays Hueman Bar)*

## Reader

Someone who works late on a Mac, feels the day go flat under the same bright panel, and wants the screen to follow *their* hours — not a medical scare, not another purple “AI launch” page.  
*(assumption from product use + philosophy note)*

## Positioning

| | LumenBar (old) | Hueman Bar (proposed) |
|---|---|---|
| Hero problem | Blue light / eye protection | Uniform light across the day |
| Hero promise | Protect / filter | Restore personal light variety |
| Metaphor | Shield, LUT, medical curve | Sky / season / human hue |
| Tone | Technical circadian suite | Calm, specific, outdoor-day honest |

## Voice

Calm, concrete, short. Describe what the screen does. Do not invent clinical outcomes. Prefer “warms through your evening” over “protects melatonin.”

Words to prefer: day, wind-down, sleep, warmth, your hours, every display.  
Words to avoid until owner supplies lawful wording: medical-grade, protects eyes, melatonin, cure, treatment, PWM-free as a health claim.

## Messaging

1. Your day has colours. Your screen forgot.
2. Set when your day starts, when you wind down, when you sleep.
3. Hueman Bar follows that arc on every monitor — offline, on your Mac.

## Visual direction (from vault, provisional)

Aligned with philosophy, not with Plexus chartreuse (that mark belongs to another product).

### Palette candidates (Nakul combos in vault `Color-Combos/Nakul-Color-Combos.md`)

| Candidate | Hex | Why it fits | Default-looks risk |
|---|---|---|---|
| **A — Desert Sand + Dark Blue** *(LOCKED)* | `#F87060` / `#102542` | Warm evening vs cool night; day/night tension | Low if we avoid purple glow and KPI cards |
| B — Ecru + Bistre | `#E1BB80` / `#352208` | Earth / sun organic | Can drift into paper-edition if serif+italic accent is overused |
| C — Cream + Hunter Green | `#FFFCDC` / `#14281D` | Outdoor, grounded | Can look “wellness generic” without a hard signature device |

**Not for Hueman:** Chartreuse `#E0FF4F` (Plexus), launch-page purple glow, pure black/white only.

Accent purpose (Visual DNA rule): **one accent reserved for the active phase of the day arc** — never decoration.

### Typography (vault `Typography/`)

App chrome stays **system** (SwiftUI / SF). Brand surfaces (site, kit, films, icon wordmark):

| Role | Provisional pick | Licence note |
|---|---|---|
| Display / wordmark | Euclid Circular or Cosmica direction (geometric, daylight clarity) from Future-Proof list — **or** a free alternative once locked | Premium; need licence before shipping files |
| UI labels in generated boards | IBM Plex Sans or Geist (as in playbook house recipe) | Confirm licence |
| Avoid | Inter/Roboto as the brand face; paper-edition italic-one-word accent trick | Tobiadonadon default look |

*(assumption: final faces wait on owner + licence)*

### Style archetype (Visual DNA)

Closest vault archetype: **Organic Flat** for marketing illustrations (soft day-arc shapes), with **Swiss International** discipline for the kit board grid. Not Technical Blueprint (that reads as dark-dev tool). Not Launch Page.

### Signature device (provisional)

A **day arc**: a simple path from cool morning through warm evening into dim sleep. Used in the icon, kit board, and onboarding preview. Not a shield. Not a sun emoji. Not a medical cross.

### Surfaces this branding round (owner confirm)

1. App icon (`Icon/AppIcon.icon` rebuilt from real vectors)
2. Style guide / brand kit board (palette, type, device, voice)
3. Typography specimens on real Hueman copy
4. Site + Product Hunt + films *after* anchor approval

## Generation stack (vault playbook)

From `GENERATION-PLAYBOOK.md` + `gpt-image-2`:

1. Prompt library: `merged_high_confidence_clean_prompts.json`, Amir 50 / Aug 2026 updates
2. Structural refs: Codex gallery (amir-2-1 brand kit layout, icons, mockups)
3. Brand refs: owner reference + locked palette/mark (once they exist)
4. Multi-ref grammar: one role per image
5. Engine: Codex OAuth (`gpt-image-2` / playbook script) — no per-image billing path

Campaign sequence: Amir Image-to-Engine (deconstruct → system → campaign deck → key visuals). Motion only after guidelines (`motion-stage.md`).

## Tobiadonadon gate (record at each board)

- Closest default look avoided?
- Signature move present?
- Swap test with mark covered?

## Owner corrections needed

1. Confirm or rewrite the one-liner and positioning table
2. Pick palette candidate A / B / C (or supply another)
3. Supply or approve one reference image for deconstruction
4. Confirm surfaces for round 1
5. Rule on typefaces (premium licence vs free substitutes)
