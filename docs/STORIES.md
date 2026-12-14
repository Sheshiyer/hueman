# User Stories (`HuemanBar`)

Built from `docs/BRIEF.md` and `docs/research/blue-light-filter-research.md` following the BAMA `user-stories` workflow.

## Milestone 1: Core Gamma LUT & Preset Engine (`M1`)

### S-UI-001 My light and menu bar

I can read my current light, adjust it or pause without opening another page. The temperature and brightness controls keep the other value intact. A timed pause survives relaunch and resumes the previous mode.

- [snap] `presets-light.png` and `presets-dark.png` cover the scene, preset grid and display check. `menu-light.png` and `menu-dark.png` cover the compact controls.
- [self] Check independent sliders, preserving Manual across a pause and relaunch, overlay persistence, duplicate app rules and a manual break with reminders off.

### S-001 Apply exact 101-step Kelvin LUT and PWM-free brightness
As the user, I select a color temperature (`0K–10000K`) and brightness (`10%–120%`) so my display's blue/green light and luminance update smoothly via CoreGraphics gamma tables.
Screens: `presets-light.png`, `presets-dark.png`
Acceptance:
- [unit] `KelvinLUT.rgb(forKelvin:)` matches the exact 101-step float table extracted from `Iris.app` (`0x100be0d50`), returning `(1.0, 0.0, 0.0)` at `0K`, `(1.0, 0.774, 0.520)` at `3400K`, and `(1.0, 1.0, 1.0)` at `6500K`.
- [unit] `GammaRampBuilder.buildTables(...)` generates 256-entry `(R, G, B)` float tables with `pow(brightness * ramp * channel, 1.0 / gammaFixer)` and supports `120%` Movie gamma boost and `1.0 - ramp` hardware LUT inversion.
- [self] Calling `DisplayGammaEngine.apply(...)` succeeds or cleanly records simulated tables in headless/snapshot mode and restores neutral tables on pause/quit.
Status: done

### S-002 Switch between Automatic, Manual, and Paused automation modes
As the user, I switch between `Automatic`, `Manual`, and `Paused` modes (or pause for 1 hour) from the window or menu bar.
Screens: `presets-light.png`, `presets-dark.png`
Depends: S-001
Acceptance:
- [unit] In `Automatic` mode, `CircadianScheduler` interpolates Day, Night, and Sleep temperature/brightness values across configurable transition windows.
- [unit] In `Manual` mode, the manual Kelvin/Brightness overrides or active preset's night target apply immediately regardless of clock time.
- [unit] In `Paused` mode, effective output returns to `6500K / 100%` with all overlays hidden.
- [snap] The top mode bar and live status card display active mode, phase (`Day`, `Night`, `Sleep`), Kelvin, and Brightness.
Status: done

### S-003 Select any of the 11 preset types (Max & Gentle profiles)
As the user, I click any of the 11 preset tiles and toggle between **HuemanBar Max** and **HuemanBar Gentle** profiles.
Screens: `presets-light.png`, `presets-dark.png`
Depends: S-001, S-002
Acceptance:
- [unit] Every `FilterPresetType` provides exact Day, Night, and Sleep Kelvin/Brightness targets for both `.pro` and `.standard` tiers matching `iristech.co/type-dropdown-help/`.
- [unit] `Programming` and `Biohacker` enable gamma LUT inversion; `Reading` enables E-Ink Grayscale; `Dark` enables the radial vignette spotlight; `Movie` sets `6500K / 120%`; `Overlay` enables the Color Therapy overlay.
- [snap] All 11 presets show an icon and a short description. The selected preset has a checkmark and border. Tooltips include the current phase and target.
Status: done

## Milestone 2: Schedule, Overlay & Eye Health (`M2`)

### S-004 Configure Day, Night, and Sleep curves & 24-hour circadian preview
As the user, I customize Day, Night, and Sleep temperatures, brightness levels, and transition times on the `Schedule` page and preview the 24-hour solar curve.
Screens: `schedule-light.png`, `schedule-dark.png`
Depends: S-002
Acceptance:
- [snap] The `Schedule` page renders sliders for Day, Night, and Sleep Kelvin (`0K–10000K`) and Brightness (`10%–120%`), plus an interactive 24-hour circadian curve chart and transition preview slider.
- [self] Dragging the transition preview or changing schedule hours updates the interpolated Kelvin/Brightness readout.
Status: done

### S-005 Customize color therapy overlays, dark vignette, and screen effects
As the user, I configure the 12 color therapy overlay pigments, Dark mode radial vignette radius/opacity, E-Ink grayscale, and Gamma Fixer on the `Overlay & Effects` page.
Screens: `effects-light.png`, `effects-dark.png`
Depends: S-003
Acceptance:
- [unit] All 12 `OverlayPigment` cases match the exact RGB values decompiled from `OverlayScreen::get_color_values` (`0x10005a880`) scaled by `(100 - dim) / 100`.
- [snap] The `Overlay & Effects` page shows the 12 color therapy swatches, vignette radius/opacity sliders, and effect toggles.
Status: done

### S-006 Manage 20-20-20 Eye Rest Timer and Color-Critical App Pausers
As the user, I configure the eye rest reminder timer and specify apps (such as Photoshop, Figma, Blender, Final Cut Pro) that automatically pause blue-light filtering when active.
Screens: `eyerest-light.png`, `eyerest-dark.png`
Depends: S-002
Acceptance:
- [unit] `AppPauserMonitor` detects when a frontmost bundle ID matches an enabled `AppPauseRule` and temporarily suspends filtering.
- [unit] `RestTimerEngine` tracks work and rest intervals and triggers break reminders.
- [snap] The `Eye Rest & Pausers` page displays the timer ring, quick start/reset controls, and the app pauser list.
Status: done

### S-007 Inspect live gamma curves and display status
As the user, I open **Diagnostics** to inspect the current gamma curves, connected displays and output status.
Screens: `diagnostics-light.png`, `diagnostics-dark.png`
Depends: S-001
Acceptance:
- [snap] The page shows three labeled channel curves, a link to Displays, the app version and the last output status.
Status: done

## Dropped
- Paid license keys and trial expiration timers (all Pro presets and features are free and local).


### S-ONB-001 Day-cycle onboarding
As a first-time user I set day start, wind-down, and sleep hours so Automatic mode follows my day.
- [x] Step 1 shows three hour controls and optional sun times. *(selftest: Onboarding sheet + hours persist)*
- [x] Finish leaves Automatic mode using those hours. *(selftest: Onboarding completion persists; Kelvin noon vs evening)*
- [x] Skip completes onboarding without forcing schedule changes beyond defaults.
- [x] [snap] `onboarding-light.png` / `onboarding-dark.png` show the day-cycle step.
Status: done

## Milestone 3: BAMA UI upgrade + brand fold (`M3`)

Work against [daveebbelaar/bama](https://github.com/daveebbelaar/bama) skills (`mac-design`, `design-system`, `layout-grid`, `build-and-verify`, `improve-loop`) without breaking Hueman lock (Desert Sand / Dark Blue, day arc, no medical copy).

### S-UI-010 Brand-locked chrome pass
As the user, every sidebar page and Settings tab uses system chrome with Hueman accent only; empty states and labels match Seasoned Desk voice.
Acceptance:
- [x] Appearance Settings lists Hueman accent; default is Hueman Desert.
- [x] No Inter/Roboto as brand face in marketing surfaces; app remains SF.
- [x] No melatonin / protects-eyes / medical-grade strings in UI copy (`rg` clean on Sources).
- [x] [snap] Targeted pages light+dark after pass; grid-lint PASS (2026-12-05).
Depends: S-ONB-001
Status: done

### S-UI-011 Onboarding visual polish
As a first-time user, onboarding shows the day-arc / phase strip so the schedule metaphor is obvious before I finish.
Acceptance:
- [x] Selecting a phase updates its landscape and light preview.
- [x] [snap] `onboarding-light.png` / `onboarding-dark.png` exist.
- [x] [self] Day-cycle selftests still PASS (39).
Depends: S-ONB-001, S-UI-010
Status: done

### S-UI-012 Layout-grid and snapshot gate
As the agent, I cannot call a UI milestone done until snap + grid-lint + layout JSON check PASS.
Acceptance:
- [x] Full snap suite (all sidebar pages + onboarding + settings) light/dark — 2026-12-05.
- [x] `tools/grid-lint.sh` PASS.
- [x] `swift tools/check-layout.swift docs/screenshots/*-layout.json` PASS.
- [x] `APP_SNAPSHOT_PAGES=all` treated as wildcard (Snapshot.swift fix).
Depends: S-UI-010
Status: done

### S-FEAT-001 Schedule copy = Day / Wind-down / Sleep
As the user, Schedule and status chrome use the brand phase names (not only Night) where the product already stores wind-down.
Acceptance:
- [x] Visible labels prefer Day, Wind-down, Sleep (`CircadianPhase.title`, Schedule page, presets strip, onboarding).
- [x] [self] Hours → Kelvin behaviour unchanged (selftest PASS).
Depends: S-004
Status: done

## Milestone 4 · Hueman 2.1

### S-ONB-002 Set up without surprises

First launch or Replay Welcome opens a three-step sheet. Set local hours, compare
curves on the day arc, then review the schedule and choose optional reminders.
Back keeps edits. Return advances. Escape starts paused on first launch or cancels
a replay. Show conflicting hours inline. Previewing must leave the desktop alone.
Verify the saved settings after reload, including the previous mode on replay.

### S-DESK-001 Use Hueman from the system tray

Windows and Linux users can set a schedule, adjust warmth and brightness,
pause, resume and quit. The window stays usable without a tray. An unavailable
display backend explains what to do and never reports a simulated filter as active.
Test restoration on pause and quit and compare phase changes with HuemanBarKit.

