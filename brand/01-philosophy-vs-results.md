# Hueman Bar — philosophy versus results

Working name: **Hueman Bar**. This note separates the *why* from the *what ships*. Claims about health outcomes stay out of product copy unless the owner supplies substantiated wording. The philosophy here is positioning and product intent, not a medical claim.

## Philosophy (why this exists)

People were seasoned by changing light. The outdoor day is not one colour: morning is cooler and higher, evening warms and falls, night is dim. Bodies and attention learned that rhythm for a long time before screens existed.

Modern trouble is often blamed on “technology.” A sharper cut: the problem is **uniform light**. A bright, cool panel at midnight is noon for the eyes. The same Kelvin all day is a flat sky. Uniformity, not silicon itself, is what the app pushes against.

**Hueman** names the human in the hue. The product’s job is not to scare people away from screens. It is to put **integrative, personal light cycles** back on the desk: the person’s day start, wind-down, and sleep times shape what the screen does, the way the sun once did.

Workplace reference for the brand: the outdoor day is the original workplace lighting. The Mac is a small window that forgot the sky. Hueman Bar is that window remembering.

Signature move (candidate for the brand lock): *the screen’s warmth follows your day, not a fixed filter.*

## Results (what the software actually does)

These are observable product outcomes. They are not proof of sleep quality, melatonin, or eye “protection.”

| Result | How it shows up |
|---|---|
| Personal day curve | First run sets day start, wind-down, and sleep; Automatic mode interpolates Kelvin and brightness between those hours |
| Optional sun seed | Approximate sunrise/sunset from time zone (no location permission) can seed those hours |
| Soft / strong curves | Two intensity tiers change how far the look moves, without medical framing |
| Per-display memory | Each monitor can follow, stay off, or keep its own look |
| Pause and resume | Timed pause returns the calibrated look when needed (photo/video work) |
| Quiet desk habits | Optional look-away timer and quiet sound cues |
| Local only | Settings on disk; no account, no telemetry |

Old LumenBar framing that this rebrand leaves behind: “medical-grade,” “protecting eyes,” “melatonin protection,” and blue-light fear as the hero story. The new hero story is **restoring variety in light across a personal day**.

## Philosophy → brand → product map

| Philosophy | Brand expression | Product result |
|---|---|---|
| Seasoned by the sun’s changing colour | Palette that moves from day cool to evening warm; no purple neon launch look | Day / night / sleep phase targets |
| Uniform light is the problem | Signature device: a day arc, not a shield or medical cross | Schedule hours owned by the person |
| Integrative biorhythms | Onboarding asks for *your* times, not a birth-date score | Existing `dayStartHour` / `nightStartHour` / `sleepStartHour` |
| Technology can help by remembering the sky | Calm native Mac chrome; brand lives in accent, icon, site, films | System controls + custom accent only |
| Specific, not generic AI look | Tobiadonadon checks: avoid paper / launch / dashboard / dark-dev defaults; one signature move; swap test | Site, icon, and kit must fail the swap test when the mark is covered |

## What we will not claim in results copy

- That the app cures insomnia, eye disease, or hormonal imbalance
- That a stronger curve is “medical”
- That PWM-free brightness is a clinical benefit unless separately substantiated
- That birth-date “biorhythm” numerology is part of the product (it is not)

Integrative biorhythm here means **the user’s own daily light cycle**, wired into Automatic mode.

## Source stack used for this framing

- Product brief and engine: `docs/BRIEF.md`, `Sources/LumenBarKit/LumenEngine.swift`, `SolarSchedule.swift`
- Method: vault `03-Resources/Design/` + `brand-system-from-reference` (Amir: image → system → campaign)
- Quality gate: Tobiadonadon default-looks / signature move / swap test
- Workplace / sky metaphor: outdoor day as reference lighting; FT bookmark of multi-year sun path photography as *inspiration only*, not a logo to copy
