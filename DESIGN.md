---
name: WipeLock
description: A free Mac app that locks the keyboard and trackpad while you clean, presented as a piece of hardware you can poke.
colors:
  signal-orange: "#ff4f00"
  signal-orange-deep: "#c73c00"
  aluminium-field: "#d6d6d1"
  alloy-panel: "#e9e9e5"
  alloy-highlight: "#f4f4f1"
  machined-groove: "#bdbdb7"
  hairline-edge: "#a8a8a2"
  ink: "#141414"
  ink-muted: "#4a4a46"
  lcd-black: "#0d0e0d"
  lcd-lit: "#ecece6"
  lcd-dim: "#8a8b85"
  lcd-unlit: "#23241f"
  lcd-bezel: "#000"
  lcd-inner-shadow: "rgb(0 0 0 / 0.8)"
  highlight: "#fff"
  keycap-shine: "rgb(255 255 255 / 0.55)"
  keycap-shine-pressed: "rgb(255 255 255 / 0.4)"
  switch-track: "#c9c9c4"
typography:
  display:
    fontFamily: "Hanken Grotesk, system-ui, sans-serif"
    fontSize: "clamp(2.6rem, 5.2vw, 4.6rem)"
    fontWeight: 750
    lineHeight: 0.98
    letterSpacing: "-0.04em"
  headline:
    fontFamily: "Hanken Grotesk, system-ui, sans-serif"
    fontSize: "clamp(2rem, 3.6vw, 3rem)"
    fontWeight: 700
    lineHeight: 1.02
    letterSpacing: "-0.035em"
  title:
    fontFamily: "Hanken Grotesk, system-ui, sans-serif"
    fontSize: "21px"
    fontWeight: 700
    letterSpacing: "-0.015em"
  body:
    fontFamily: "Hanken Grotesk, system-ui, sans-serif"
    fontSize: "17px"
    fontWeight: 400
    lineHeight: 1.55
  label:
    fontFamily: "Hanken Grotesk, system-ui, sans-serif"
    fontSize: "13px"
    fontWeight: 600
  lede:
    fontFamily: "Hanken Grotesk, system-ui, sans-serif"
    fontSize: "clamp(1.05rem, 1.4vw, 1.2rem)"
    fontWeight: 400
    lineHeight: 1.55
  brand:
    fontFamily: "Hanken Grotesk, system-ui, sans-serif"
    fontSize: "19px"
    fontWeight: 750
    letterSpacing: "-0.02em"
  control:
    fontFamily: "Hanken Grotesk, system-ui, sans-serif"
    fontSize: "16px"
    fontWeight: 650
  status:
    fontFamily: "Hanken Grotesk, system-ui, sans-serif"
    fontSize: "14px"
    fontWeight: 600
  label-sm:
    fontFamily: "Hanken Grotesk, system-ui, sans-serif"
    fontSize: "12px"
    fontWeight: 600
  keycap-sub:
    fontFamily: "Hanken Grotesk, system-ui, sans-serif"
    fontSize: "11px"
    fontWeight: 650
  keycap-legend:
    fontFamily: "Hanken Grotesk, system-ui, sans-serif"
    fontSize: "26px"
    fontWeight: 600
    lineHeight: 1
  lcd-chip:
    fontFamily: "Doto, Hanken Grotesk, system-ui, sans-serif"
    fontSize: "20px"
    fontWeight: 800
    lineHeight: 1
  lcd-display:
    fontFamily: "Doto, Hanken Grotesk, system-ui, sans-serif"
    fontSize: "clamp(34px, 4vw, 46px)"
    fontWeight: 800
    lineHeight: 1
    letterSpacing: "0.02em"
  lcd-readout:
    fontFamily: "Doto, Hanken Grotesk, system-ui, sans-serif"
    fontSize: "clamp(22px, 2.4vw, 28px)"
    fontWeight: 800
    lineHeight: 1
    fontFeature: "tnum"
  mono:
    fontFamily: "ui-monospace, SF Mono, Menlo, monospace"
    fontSize: "15px"
    fontWeight: 500
    lineHeight: 1.8
rounded:
  hairline: "1px"
  segment: "1.5px"
  wiper: "4px"
  tag: "6px"
  chip: "9px"
  button-sm: "10px"
  button: "12px"
  keycap-sm: "11px"
  keycap: "13px"
  screen: "14px"
  code: "16px"
  panel-sm: "22px"
  panel: "26px"
  pill: "999px"
spacing:
  xs: "8px"
  sm: "12px"
  md: "18px"
  lg: "24px"
  gutter: "clamp(32px, 5vw, 72px)"
  section: "clamp(72px, 10vw, 120px)"
components:
  button-primary:
    backgroundColor: "{colors.signal-orange}"
    textColor: "{colors.ink}"
    typography: "{typography.label}"
    rounded: "{rounded.button}"
    padding: "0 20px"
    height: "46px"
  button-primary-hover:
    backgroundColor: "#e84800"
  button-secondary:
    backgroundColor: "{colors.alloy-highlight}"
    textColor: "{colors.ink}"
    rounded: "{rounded.button}"
    padding: "0 20px"
    height: "46px"
  button-secondary-hover:
    backgroundColor: "#ffffff"
  button-small:
    rounded: "{rounded.button-sm}"
    padding: "0 14px"
    height: "38px"
  panel:
    backgroundColor: "{colors.alloy-panel}"
    rounded: "{rounded.panel}"
    padding: "22px 26px 26px"
  lcd-screen:
    backgroundColor: "{colors.lcd-black}"
    textColor: "{colors.lcd-lit}"
    rounded: "{rounded.screen}"
    padding: "20px 22px"
  lcd-chip:
    textColor: "{colors.lcd-lit}"
    typography: "{typography.lcd-readout}"
    rounded: "{rounded.chip}"
    height: "52px"
  keycap-light:
    backgroundColor: "{colors.alloy-highlight}"
    textColor: "{colors.ink}"
    rounded: "{rounded.keycap}"
    width: "74px"
    height: "70px"
  keycap-orange:
    backgroundColor: "{colors.signal-orange}"
    textColor: "{colors.ink}"
    rounded: "{rounded.keycap}"
  code-block:
    backgroundColor: "{colors.lcd-black}"
    textColor: "{colors.lcd-lit}"
    typography: "{typography.mono}"
    rounded: "{rounded.code}"
    padding: "24px 26px"
---

# Design System: WipeLock

Scope: this system covers the website in `site/` only. The native macOS app in `Sources/` still uses an older car-wash look (and its duck app icon); it is not part of this system and none of these rules describe it.

## Overview

**Creative North Star: "The Instrument Faceplate"**

The page is a piece of hardware, not a marketing page with a screenshot. A light anodised-aluminium field carries flat alloy panels with hairline edges, a recessed black dot-matrix display, real keycaps with side walls, and a toggle switch. The visitor pokes the panel and the display answers. The pinned reference is Teenage Engineering: industrial, exact, quietly playful through mechanism rather than through mascots or cartoon art.

Density is calm. Two-column grids split a short claim on the left from the evidence on the right (the live panel, a numbered install list, a spec sheet, a terminal). Text is set in one grotesk at heavy weights with tight negative tracking for headlines; the dot-matrix face appears only on the display and on step numerals, where a device would print numbers. Everything else is grey-on-grey with a single signal orange reserved for things that are live or actionable.

The site must not read as childish (a durable brand commitment): character comes from machined detail and motion that behaves like a mechanism, never from illustration.

**Key Characteristics:**
- Warm light-grey aluminium field with slightly lighter alloy panels; no white page.
- One signal orange, used only for live state and the primary action.
- A black LCD surface (display, code block) set into the alloy with a groove ring.
- Hanken Grotesk for all reading text; Doto dot-matrix only for device readouts.
- Physical depth on physical objects (panel, keycaps, switch); flat everywhere else.
- Ruled lists (hairline grooves, a 2px ink top rule) instead of cards.

## Colors

A near-neutral warm grey alloy palette with one saturated signal orange and a black display.

### Primary
- **Signal Orange** (signal-orange): the lock LED, the ⌘ keycap, primary buttons, the focus ring, the clean-meter's leading segment, blocked-click chips and rings, the terminal prompt and the wiper blade's rubber edge. It always means "live" or "do this".
- **Signal Orange, Deep** (signal-orange-deep): the border of primary buttons, the side wall of the orange keycap, the trailing edge of the wiper, and the install step numerals (where plain orange would be too light on the field to read).

### Neutral
- **Aluminium Field** (aluminium-field): the page background and the translucent topbar (86% alpha with blur). Also the browser `theme-color`.
- **Alloy Panel** (alloy-panel): the demo faceplate.
- **Alloy Highlight** (alloy-highlight): secondary button faces, light keycaps, the skip link's text.
- **Machined Groove** (machined-groove): every hairline rule between sections, list rows and spec rows, and the 4px ring that seats the LCD and code block into the alloy.
- **Hairline Edge** (hairline-edge): the 1px border on buttons and the panel.
- **Ink** (ink): headings, button labels, the 2px top rule on the steps and spec sheet.
- **Ink, Muted** (ink-muted): lede, body copy in sections, nav links, captions, list labels.

### Display (LCD)
- **LCD Black** (lcd-black): the dot-matrix display and the terminal block.
- **LCD Lit** (lcd-lit): lit text, chip borders and lit meter segments on the display.
- **LCD Dim** (lcd-dim): labels on the display and terminal output lines.
- **LCD Unlit** (lcd-unlit): unlit meter segments.

### Named Rules
**The One Signal Rule.** Orange is the only chromatic colour on the page and it marks only live state or the primary action. If it isn't on, blocked, or the thing to press, it is grey.

**The Dark Glass Rule.** Black appears only as a display surface (the LCD and the terminal), always inset into the alloy with the groove ring. The page never goes dark.

## Typography

**Display Font:** Hanken Grotesk (with system-ui, sans-serif), self-hosted variable 400–800
**Readout Font:** Doto (with Hanken Grotesk), self-hosted variable 600–900
**Mono Font:** ui-monospace (SF Mono, Menlo)

**Character:** A tight, heavy grotesk does all the talking; the dot-matrix face is the device's own voice and only speaks on the display.

### Hierarchy
- **Display** (750, clamp 2.6–4.6rem, 0.98, -0.04em): the hero headline only.
- **Headline** (700, clamp 2–3rem, 1.02, -0.035em): section titles.
- **Title** (700, 21px, -0.015em): install step titles.
- **Body** (400, 17px / 16px under 640px, 1.55): all copy. Lede at clamp 1.05–1.2rem capped at 34ch; section copy capped at 42ch; list copy at 58–62ch.
- **Label** (550–650, 13–15px): definition-list terms, nav links (550, 15px), button labels (650, 16px; 15px small), LCD labels (600, 13px).
- **LCD Display** (Doto 800, clamp 34–46px, uppercase, +0.02em): the "Locked" / "Unlocked" title on the screen.
- **LCD Readout** (Doto 800, 22–36px, tabular figures): countdown, counters, meter value, report figures, and the 44px step numerals.

### Named Rules
**The Device Voice Rule.** Doto is for numbers and status a machine would print: display readouts, counters, step numerals. Never for headlines, body copy or buttons.

**The Plain Colon Rule.** Time separators inside Doto readouts are set in Hanken Grotesk 700, because Doto's own colon reads as a dagger at display sizes.

## Layout

A centred page column of `min(1200px, 100% - 48px)` (100% - 32px under 640px). The hero and every section use the same two-column grid, 5fr claim to 7fr evidence, with a fluid gutter (clamp 32–72px). The hero fills the first viewport (100svh less the topbar) with the panel at full size on the right. Sections are separated by a 1px groove rule and padded clamp 72–120px vertically.

The topbar is sticky, translucent and blurred, with the brand mark left, three anchor links pushed right, and a small primary Download button.

Spacing is set in small steps (8, 12, 18–20, 24, 28px) rather than a strict scale; component internals sit at 8–14px gaps, column stacks at 18–24px.

Responsive: under 960px both grids collapse to one column and the hero drops its full-height rule. Under 640px the nav hides (Download stays), the hero reorders so the panel comes directly after the lede and before the spec strip, keycaps shrink to 58×56 and lose their sub-legends, and spec rows stack term over description.

## Elevation & Depth

Hybrid. Flat surfaces (the field, sections, lists) carry no shadow and separate with hairline rules. Physical objects get physical depth: the panel floats on a long, soft drop shadow; keycaps have a hard side wall plus a soft cast shadow; the switch track is inset; displays are recessed into the alloy.

### Shadow Vocabulary
- **Object float** (`0 40px 70px -40px rgb(20 20 20 / 0.5), 0 12px 24px -16px rgb(20 20 20 / 0.25)`): the demo panel only.
- **Button lift** (`0 6px 14px -10px rgb(20 20 20 / 0.5)`): resting buttons; collapses to `0 2px 6px -4px` on press with a 1px drop.
- **Keycap wall** (`inset 0 1px 0 rgb(255 255 255 / 0.55), 0 6px 0 <side colour>, 0 12px 18px -8px rgb(20 20 20 / 0.5)`): the 6px hard offset is the key's side wall; pressing moves the cap down 5px and the wall to 1px.
- **Seated display** (`inset 0 0 0 1px #000, inset 0 2px 14px rgb(0 0 0 / 0.8), 0 0 0 4px <groove>, 0 1px 0 5px #fff`): the LCD; the code block uses the same ring without the inner glow.
- **Live glow** (`0 0 0 2px rgb(255 79 0 / 0.18), 0 1px 8px rgb(255 79 0 / 0.55)`): the lock LED while locked.

### Named Rules
**The Real Object Rule.** Only things that are objects in the world (the faceplate, keycaps, switch, displays, buttons) get depth. Text blocks, lists and sections stay flat and ruled; there are no cards.

**The Side Wall Rule.** A hard, zero-blur offset shadow exists only as a keycap's side wall. It is not a general decoration.

## Shapes

Soft machined corners scaled to object size: 26px on the faceplate (22px on mobile), 16px on the code block, 14px on the display, 13px on keycaps, 12px on buttons, 10px on small buttons, 9px on display chips, 6px on the "Blocked" tag. The switch is a full pill. LEDs and click rings are circles. The brand mark is a black rounded square holding a light keycap with an orange dot.

Lines are the other form language: 1px groove rules between rows, a 2px ink top rule opening the steps list and spec sheet, and a 1px hairline edge around buttons and the panel.

## Components

### Buttons
Flat alloy faces with a hairline edge and a slight lift; tactile, not glossy.
- **Shape:** gently rounded (12px; 10px small).
- **Primary:** signal orange face, deep orange border, ink label at 650 / 16px, 46px tall with 20px side padding.
- **Secondary:** alloy highlight face, hairline edge border, ink label.
- **Hover / Focus:** face lightens (secondary to white, primary to #e84800) over 160ms; press drops 1px and tightens the shadow; focus is the global 2px orange outline at 3px offset.
- **Small:** 38px tall, 14px padding, 15px label; used in the topbar.

### Demo Panel (signature)
The faceplate the whole page is built around: alloy panel, hairline edge, object-float shadow, 26px corners, crosshair cursor. Head row holds the LED and a status line; then the display; then the keycap row and the lock switch. Focus shows a 2px orange outline at 5px offset. Blocked clicks leave a 44px orange ring that scales out with a small ink "Blocked" tag.

### LCD Display
A recessed black display with a faint 4px dot-grid overlay at 4.5% white. Rows of Doto readouts with dim Hanken labels. Each blocked key drops in as a lit outlined chip (52px, 1.5px lit border, 9px corners); clicks show as orange chips; older chips fade out under a left-edge mask. A 20-segment meter (7×16px bars, 1.5px corners) lights in lit grey with an orange leading segment. Unlocking runs a 14px wiper blade across the screen over 900ms, revealing the session report behind it.

### Keycaps
Square-ish caps (74×70px, 13px corners) with a top-left legend at 26px and a small sub-legend. Three finishes: light, dark (#2e2e2c face, ink-dark wall, light legend) and orange (signal orange with deep orange wall). They press down 5px in 90ms when the matching modifier is held.

### Lock Switch
A 78×36px inset pill track with a 44×30px white-to-light-grey knob carrying a 2px orange index line; unlocking slides the knob 28px right over 260ms and greys the index line. The label sits under the track.

### Navigation
Sticky translucent topbar (field colour at 86%, 14px blur, 8% ink bottom rule). Links in muted ink at 550 / 15px, darkening to ink on hover. Under 640px the links hide and only the brand and Download remain.

### Ruled Lists
Steps and the spec sheet open with a 2px ink rule and separate rows with 1px groove rules. Steps use a 72px numeral column with Doto 800 numerals in deep orange; the spec sheet uses a 140px bold term column. The hero spec strip is a two-column ruled definition list with small muted terms over bold values.

### Terminal Block
LCD black with lit text in 15px mono at 1.8 line height, 16px corners, the groove ring, orange unselectable `$` prompts and dim output lines.

## Do's and Don'ts

### Do:
- **Do** keep orange (#ff4f00) for live state and the primary action only: LED, ⌘ key, primary button, focus ring, blocked feedback.
- **Do** inset every black surface into the alloy with the 4px groove ring and 1px white lip.
- **Do** set device numbers and status in Doto 800 with tabular figures, and set colons in Hanken Grotesk.
- **Do** separate content with 1px groove rules and open lists with a 2px ink rule instead of using cards.
- **Do** give physical objects physical behaviour: keys press 5px, buttons drop 1px, the switch knob slides, all on `cubic-bezier(0.16, 1, 0.3, 1)`.
- **Do** collapse all animation and transitions to 1ms under prefers-reduced-motion, and skip the click rings entirely.
- **Do** let Tab and browser shortcuts through any demo that catches keys.

### Don't:
- **Don't** use a dark page background or a dark hero; black belongs to displays only.
- **Don't** introduce a second accent colour or tint the greys toward a hue.
- **Don't** use mascots, the rubber-duck art or cartoon illustration on the site; the duck stays the native app's icon.
- **Don't** set headlines, body copy or buttons in Doto.
- **Don't** use hard zero-blur offset shadows outside keycap side walls.
- **Don't** wrap sections or list items in shadowed cards.
- **Don't** apply this system to the native app in `Sources/` without a separate decision; it currently has its own car-wash look.
