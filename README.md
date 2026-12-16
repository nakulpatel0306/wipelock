# WipeLock - Lock Your Mac's Keyboard And Trackpad While You Clean

A small macOS utility that locks the keyboard and trackpad so you can wipe them down. A fullscreen cover goes up on every display, styled as a piece of hardware: an aluminium panel with a dot-matrix display that logs every key press, click and swipe it swallows. One shortcut brings it all back. Try the browser demo on the **[website](https://nakulpatel0306.github.io/wipelock/)**.

![The WipeLock lock screen: an aluminium panel on a light grey field. A black dot-matrix display reads LOCKED with a 9:22 auto-unlock countdown, a row of blocked inputs (A, Z, Click, Space, K, L, Scroll), a clean meter at 55% and 014 blocked. Below it sit Command, Shift and U keycaps and the line Press Cmd Shift U to unlock](docs/lock-screen.png)

## Download

<img src="docs/icon.png" alt="The WipeLock app icon: a light grey keycap with an orange dot on a black rounded tile" width="128" align="right">

**[Download WipeLock](https://github.com/nakulpatel0306/wipelock/releases/latest)** (free, macOS 11 or later, Apple silicon and Intel). Unzip it, drag **WipeLock.app** into **Applications** and open it from there.

The first time you open it:

1. **Open Anyway.** WipeLock is free and isn't notarized by Apple (that needs a paid developer account), so macOS shows *"WipeLock" Not Opened*. Click **Done**, then go to System Settings > Privacy & Security, scroll down to Security and click **Open Anyway** next to the WipeLock message. Enter your password, then click **Open Anyway** once more when macOS asks again. Right-clicking the app and choosing Open no longer skips this on macOS 15 and later.
2. **Allow Accessibility.** WipeLock needs Accessibility access to block input. Click **Open System Settings** when it asks, switch on WipeLock in Privacy & Security > Accessibility, then open WipeLock again.

From then on, opening WipeLock locks straight away. Press **Cmd + Shift + U** to unlock.

**Updating:** macOS ties Accessibility access to the app's signature, and each new version has a new one. If a new version keeps asking even though WipeLock is switched on, select it in Privacy & Security > Accessibility, remove it with the minus button, then open WipeLock again (or run `tccutil reset Accessibility dev.nakulpatel.wipelock`).

## At a Glance

- **Stack:** Swift, AppKit, Core Animation, Core Graphics event taps (no external libraries)
- **Platforms:** macOS 11+, Apple silicon and Intel
- **State:** Complete

## Features

- Blocks keys, clicks, scrolling, trackpad gestures and media keys
- Fullscreen cover on every connected display
- Unlock with Cmd + Shift + U, with keycaps that press down as you hold them
- Every blocked key drops onto the display as a lit chip with its label; clicks and scrolls show up in orange
- A 20-segment clean meter that fills as you wipe, plus a countdown and a count of blocked inputs
- Unlocking sends a wiper blade across the display, leaving a report of the session behind it
- Auto unlocks after 10 minutes, or any number of minutes you pass in
- Every animation switches off when Reduce Motion is on
- Runs as a double-click app or from the terminal; opened from Finder, it explains what it needs in an alert instead of printing it

![The unlocked panel: the display reads UNLOCKED, Session END, with Time locked 1:14, Inputs blocked 31 and Clean 100%, above the line Keyboard and trackpad are yours again](docs/unlocked.png)

## How It Works

WipeLock installs a Core Graphics event tap at the head of the HID event stream and returns `nil` for every event it sees, so input is dropped before any app gets it. The tap watches for Cmd + Shift + U and keeps a count of what it caught, and macOS's presentation options hide the Dock and menu bar and turn off app switching and Force Quit while the cover is up. A one-second timer is the safety net: when it runs out, the tap is switched off and the app quits.

## Project Structure

```
.
├── Sources/
│   ├── main.swift          # Reads the arguments, starts the tap, puts up the covers, runs the countdown
│   ├── Settings.swift      # Usage, constants, and whether messages print or show as alerts
│   ├── Permission.swift    # Accessibility check, with an alert when opened from Finder
│   ├── Lock.swift          # Lock state, the event tap and unlocking
│   ├── Views.swift         # The cover: the aluminium panel, keycaps and status light
│   ├── Display.swift       # The dot-matrix display: input log, clean meter, report and wiper
│   └── Theme.swift         # Palette, fonts and text outlines
├── Resources/              # Hanken Grotesk and Doto, the app's fonts, and their licence (SIL OFL)
├── scripts/
│   ├── build.sh            # Builds a universal WipeLock.app and the release zip
│   └── make-icon.swift     # Draws the keycap app icon at every size
├── site/                   # The website, deployed to GitHub Pages
└── docs/                   # README images
```

## Running Locally

Needs the Xcode Command Line Tools (`xcode-select --install`).

1. Clone the repo:
   ```bash
   git clone https://github.com/nakulpatel0306/wipelock.git
   cd wipelock
   ```
2. Build the app:
   ```bash
   ./scripts/build.sh
   ```
   This builds a universal, ad-hoc signed `build/WipeLock.app` and zips it to `dist/WipeLock-1.1.0.zip`. Open the app and allow it in Accessibility as above. Each rebuild changes the signature, so run `tccutil reset Accessibility dev.nakulpatel.wipelock` and allow it again after rebuilding.

Or compile and run it straight from the terminal:

```bash
swiftc Sources/*.swift -o WipeLock
./WipeLock
```

Pass a number to change the auto unlock time, e.g. `./WipeLock 5` for 5 minutes, or `./WipeLock --help` for usage. Run this way, macOS asks for Accessibility access for your terminal app instead: turn it on in System Settings > Privacy & Security > Accessibility, then run it again. A bare binary has no app bundle to load its fonts from, so its lock screen uses SF Pro and SF Mono instead.

## How to Use

- Open it, wait for the panel to appear, then clean
- Press Cmd + Shift + U to unlock
- If you forget the shortcut, it unlocks itself when the timer runs out

## License

MIT, see [LICENSE](LICENSE). The Hanken Grotesk and Doto fonts are under the SIL Open Font License, see [Resources/OFL.txt](Resources/OFL.txt).
