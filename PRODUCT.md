# Product

<!-- impeccable:product-schema 1 -->

## Platform

web (the landing page in `site/`; the product itself is a native macOS app)

## Users
Two audiences, weighted equally (confirmed 2026-12-15):
- Mac users who want to wipe down their keyboard and trackpad without typing garbage or clicking things, and need to trust and install a free, unnotarized app.
- Recruiters and portfolio visitors judging product and engineering taste.

## Product Purpose
WipeLock covers every display and blocks every key, click, scroll and gesture until you press ⌘ ⇧ U, so a Mac can be cleaned while it's on. Success: a visitor understands it in one viewport, tries the browser demo, and installs it without getting stuck on Gatekeeper or Accessibility.

## Positioning
A single-purpose utility that does one thing completely: a Core Graphics event tap drops input before any app sees it, with a 10-minute auto-unlock as a safety net.

## Capabilities and Constraints
- macOS 11 Big Sur or later, universal (Apple silicon and Intel), about 3 MB zipped.
- Free, MIT licensed, no dependencies, about 1,300 lines of Swift (AppKit, Core Animation, CGEvent tap).
- Ad-hoc signed, not notarized: first launch needs System Settings › Privacy & Security › Open Anyway, then Accessibility access.
- Unlocks after 10 minutes, or after N minutes with `WipeLock N` from a terminal. Respects Reduce Motion.
- A web page cannot lock a keyboard: the site's demo only catches input while it has focus and must let Tab and browser shortcuts through.
- Downloads come from the GitHub release `releases/latest`.

## Brand Commitments
- Name: WipeLock. Unlock shortcut: ⌘ ⇧ U.
- The site must not read as childish (user, 2026-12-15). The rubber-duck mascot is dropped from the site and, since 2026-12-16, from the native app and its icon too.
- Pinned reference for the site's look: Teenage Engineering (user's choice).

## Evidence on Hand
- The app itself, its release zip, README screenshots in `docs/`.
- No users, testimonials, download counts or press. Do not invent any.

## Product Principles
- Prove it by letting people try it: the demo leads.
- Installation friction is part of the product; explain Gatekeeper plainly.
- Never trap the visitor's keyboard on the web.
