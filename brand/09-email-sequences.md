# 09 · Email sequences (Brandmint wave 5)

Draft only — not for send until owner locks anchor, claim language, and replaces URL placeholders.

**Brand lock:** Hueman Bar · Mac menu-bar app · day, wind-down, sleep in screen colour · problem = uniform light · voice = calm, concrete, short (Seasoned Desk) · no medical or blue-light fear hooks.

**Placeholders:** `{{SITE_URL}}` · `{{DOWNLOAD_URL}}` · `{{WAITLIST_CONFIRM_URL}}` · `{{UNSUBSCRIBE_URL}}` · `{{SUPPORT_EMAIL}}`

---

## Assumptions

| # | Assumption | Owner action |
|---|------------|--------------|
| A1 | Welcome sequence triggers after first install / account creation (not waitlist-only signup). | Wire automation to install or verified email from app. |
| A2 | Day 0 = send within minutes of install; day 2 and day 5 are calendar delays from that send. | Confirm timezone and “quiet hours” policy. |
| A3 | Pre-launch sequence is for waitlist subscribers before public download exists. | Swap CTAs to `{{DOWNLOAD_URL}}` when ship-ready. |
| A4 | Launch week emails go to waitlist + optional existing users; second email is +3 days after launch. | Segment so installers do not get redundant “download” if already on app. |
| A5 | No pricing, trial length, or Mac OS version in body — add when product page is final. | Insert one line in launch email 1 if needed. |
| A6 | “Phases” always capitalised as Day, Wind-down, Sleep to match app UI. | Keep in sync with `Settings` labels. |
| A7 | Palette mention is optional flavour only (Desert Sand / Dark Blue); no hex in email. | Match site when hero ships. |

---

## 1 · Welcome sequence (post-install)

### 1.1 · Day 0 — Install welcome

**Subject:** Your screen can follow the hour

**Preview:** Set Day, Wind-down, Sleep once. Every display on your Mac.

**Body:**

Welcome to Hueman Bar.

Your day has colours. Your screen forgot. Hueman lives in the menu bar and runs a simple arc: cool through Day, warmer through Wind-down, dimmer for Sleep.

Open the menu, set the hours that match your desk, and let every connected display follow the same schedule. Nothing leaves your Mac. No account required for the rhythm — just your hours, offline.

If the panel still looks like noon at nine, you have not done anything wrong. Uniform light is the default. Hueman is the schedule.

**CTA:** Set your hours → `{{SITE_URL}}/getting-started` *(assumption: deep link or help page; else menu-bar screenshot at `{{SITE_URL}}`)*

---

### 1.2 · Day 2 — Phases tip

**Subject:** Three phases, one arc

**Preview:** Day, Wind-down, Sleep — names that match the room, not a slider guilt trip.

**Body:**

Most brightness tools ask you to chase a number. Hueman names what you already feel: **Day** for focus hours, **Wind-down** when the room softens, **Sleep** when the desk is done.

You are not fighting your display. You are aligning it. Check Settings if Wind-down should start earlier on weekdays, or if Sleep should stay a touch brighter while you read. Small moves; the whole arc shifts together.

Cool through the day. Warm through wind-down. Dim for sleep. That is the whole story — no scare, no miracle, just colour that respects the clock you chose.

**CTA:** Open phases → `{{SITE_URL}}` *(assumption: link opens app via custom URL scheme if available; otherwise Settings screenshot page)*

---

### 1.3 · Day 5 — Multi-monitor

**Subject:** Every display. Same hours.

**Preview:** One schedule across monitors — menu bar, offline, on your Mac.

**Body:**

A second monitor often pretends it is still afternoon while your laptop has already eased into Wind-down. Hueman Bar applies **one** schedule to **every** display on this Mac, so the desk reads as one room.

Plug in, unplug, work at the kitchen table — the arc you set is the arc they share. Data stays local. No cloud calendar required.

If something looks out of step, open the menu and confirm phases are enabled for all screens. Uniform light is boring; matched light is quiet.

**CTA:** See every display → `{{SITE_URL}}/displays` *(assumption: support doc exists; else `{{SUPPORT_EMAIL}}`)*

---

## 2 · Pre-launch waitlist

### 2.1 · Waitlist 1 — Tease the problem

**Subject:** Still noon at 9 p.m.?

**Preview:** The problem is uniform light — not another lecture about your eyes.

**Body:**

You are on the Hueman Bar waitlist. Thank you for caring about how your desk *feels*, not how loud a fear ad can shout.

Outdoor days cool and warm. Most panels stay one temperature all day. That mismatch is uniform light — the room changes, the screen does not. Hueman Bar is a Mac menu-bar app that puts **Day**, **Wind-down**, and **Sleep** back into your colour, on your schedule.

We are finishing the build for people who already tried the scary versions and want something calmer.

**CTA:** Stay on the list → `{{WAITLIST_CONFIRM_URL}}` *(no-op or preferences; assumption: double opt-in already done)*

---

### 2.2 · Waitlist 2 — Show the day arc

**Subject:** Cool day. Warm wind-down. Dim sleep.

**Preview:** A day arc you set once — Desert Sand warmth, Dark Blue calm, conceptually, through the hours.

**Body:**

Here is what Hueman does in plain terms.

**Day** — cooler, brighter colour for working hours. **Wind-down** — warmth creeps in as your evening does. **Sleep** — dimmer, softer, for when the desk shuts.

Set your hours. Hueman follows them. Offline. On your Mac. Every display. The palette leans Desert Sand and Dark Blue — desert warmth against night calm — without turning your inbox into a colour swatch.

No medical promises. No melatonin talk. Just a screen that stops impersonating noon.

**CTA:** Read how it works → `{{SITE_URL}}/how-it-works` *(assumption: page ships with arc diagram)*

---

### 2.3 · Waitlist 3 — Launch day CTA

**Subject:** Hueman Bar is ready for your Mac

**Preview:** Your day has colours. Your screen forgot. Download today.

**Body:**

Launch day.

Hueman Bar is in the menu bar: three phases, one schedule, every monitor on this Mac. Set Day, Wind-down, and Sleep to match your real hours — not the factory default that never moves.

Your waitlist spot was the quiet line. The loud part is over. Download, set your hours once, and let the arc run locally while you work.

We will keep emails sparse: ship notes and honest tips, not hype.

**CTA:** Download for Mac → `{{DOWNLOAD_URL}}`

---

## 3 · Launch week

### 3.1 · Launch — Ship note

**Subject:** Shipped: Hueman Bar for Mac

**Preview:** Menu bar. Day arc. Offline. Every display.

**Body:**

Hueman Bar is live.

Your day has colours. Your screen forgot. Install from the link below, open the menu-bar item, and set **Day**, **Wind-down**, and **Sleep**. The app walks every display on your Mac through that arc — cool through the day, warm through wind-down, dim for sleep — without sending your schedule to a server.

This is for the Seasoned Desk: you know what uniform light feels like. Hueman names the fix without dressing it up as medicine.

Tell us what clashes with your routine — we read `{{SUPPORT_EMAIL}}`.

**CTA:** Get Hueman Bar → `{{DOWNLOAD_URL}}`

Secondary link (text in footer): How it works → `{{SITE_URL}}`

---

### 3.2 · Launch +3 — Soft follow-up

**Subject:** Did your hours stick?

**Preview:** A two-minute check: phases, monitors, wind-down start.

**Body:**

Three days in — or three days since launch, if you have not installed yet.

If Hueman is running: open the menu and glance at which phase you are in. Does **Wind-down** start when your room actually softens? Should **Sleep** be a little dimmer on the external monitor? Adjust once; every display follows.

If you have not installed: the offer is the same. Set your hours. Every display. Offline. On your Mac. Uniform light is still the default out there; yours does not have to be.

No pressure, no countdown timers. Just a desk that matches the hour.

**CTA:** Open Hueman Bar → `{{DOWNLOAD_URL}}` *(installed users: assumption custom URL scheme `huemanbar://` or “Open app” without link)*

**CTA (alternate for installers):** Tweak wind-down → `{{SITE_URL}}/getting-started`

---

## Footer block (all sequences)

Use the same plain footer on every send:

- Hueman Bar · Mac menu-bar app · `{{SITE_URL}}`
- Questions: `{{SUPPORT_EMAIL}}`
- Unsubscribe: `{{UNSUBSCRIBE_URL}}`

---

## QA checklist (before send)

- [ ] No forbidden terms: melatonin, protects eyes, medical-grade, cure, treatment, clinical claims
- [ ] Problem framed as uniform light, not eye damage
- [ ] Phase names match app: Day, Wind-down, Sleep
- [ ] Body length ~80–150 words per email (adjust in ESP if footer pushes over)
- [ ] Placeholders replaced; no invented production URLs
- [ ] Segments: welcome vs waitlist vs launch per assumptions A1–A4