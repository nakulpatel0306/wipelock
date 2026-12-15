# WipeLock - Lock Your Mac's Keyboard And Trackpad While You Clean

A small macOS utility that locks the keyboard and trackpad so you can wipe them down, and turns your screen into a little car wash while it does. A fullscreen cover goes up on every display, every key press, click and gesture is swallowed (keys float off in soap bubbles, clicks get a comic *SPLISH!*), and one shortcut brings it all back. Try the lock screen on the **[website](https://nakulpatel0306.github.io/wipelock/)**.

![The WipeLock lock screen: a rubber duck in a shower cap above Scrub-a-dub-dub, soap bubbles carrying the keys that were pressed, comic bursts for clicks, and press Cmd Shift U to unlock, with a countdown, a shine meter and a count of blocked inputs](docs/lock-screen.png)

## Download

<img src="docs/icon.png" alt="The WipeLock app icon: a laughing rubber duck in a shower cap with a sponge and spray bottle, in suds under a shower on blue tiles" width="128" align="right">

**[Download WipeLock](https://github.com/nakulpatel0306/wipelock/releases/latest)** (free, macOS 11 or later, Apple silicon and Intel). Unzip it, drag **WipeLock.app** into **Applications** and open it from there.

The first time you open it:

1. **Open Anyway.** WipeLock is free and isn't notarized by Apple (that needs a paid developer account), so macOS shows *"WipeLock" Not Opened*. Click **Done**, then go to System Settings > Privacy & Security, scroll down to Security and click **Open Anyway** next to the WipeLock message. Enter your password, then click **Open Anyway** once more when macOS asks again. Right-clicking the app and choosing Open no longer skips this on macOS 15 and later.
2. **Allow Accessibility.** WipeLock needs Accessibility access to block input. Click **Open System Settings** when it asks, switch on WipeLock in Privacy & Security > Accessibility, then open WipeLock again.

<img src="docs/permission-alert.png" alt="WipeLock's alert asking for Accessibility access, with Open System Settings and Quit buttons" width="300">

From then on, opening WipeLock locks straight away. Press **Cmd + Shift + U** to unlock.

**Updating:** macOS ties Accessibility access to the app's signature, and each new version has a new one. If a new version keeps asking even though WipeLock is switched on, select it in Privacy & Security > Accessibility, remove it with the minus button, then open WipeLock again (or run `tccutil reset Accessibility dev.nakulpatel.wipelock`).

## At a Glance

- **Stack:** Swift, AppKit, Core Animation, Core Graphics event taps (no external libraries)
- **Platforms:** macOS 11+, Apple silicon and Intel
- **State:** Complete

## Features

- Blocks keys, clicks, scrolling, trackpad gestures and media keys
- Fullscreen cover on every connected display
- Unlock with Cmd + Shift + U, with keycaps that light up as you hold them
- Every blocked key floats up in a soap bubble with its label, and clicks and scrolls throw comic bursts like *SPLISH!* and *SQUEAK!*
- A rubber duck mascot that bobs, blinks and flinches at every poke
- A shine meter that fills as you scrub, plus a countdown and a count of blocked inputs
- Unlocking drags a squeegee across the screen to a *Squeaky clean* card with your stats
- Auto unlocks after 10 minutes, or any number of minutes you pass in
- Every animation switches off when Reduce Motion is on
- Runs as a double-click app or from the terminal; opened from Finder, it explains what it needs in an alert instead of printing it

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
│   ├── Views.swift         # The cover: keycaps, gauges, shine meter and the finish card
│   ├── Effects.swift       # Soap bubbles, comic bursts and the squeegee
│   ├── Duck.swift          # The duck mascot, drawn from the same shapes as the website's
│   └── Theme.swift         # Palette, fonts and text outlines
├── Resources/              # Fredoka, the display font, and its licence (SIL OFL)
├── scripts/
│   ├── build.sh            # Builds a universal WipeLock.app and the release zip
│   └── make-icon.swift     # Draws the app icon from the app's duck and bubbles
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
   This builds a universal, ad-hoc signed `build/WipeLock.app` and zips it to `dist/WipeLock-1.0.0.zip`. Open the app and allow it in Accessibility as above. Each rebuild changes the signature, so run `tccutil reset Accessibility dev.nakulpatel.wipelock` and allow it again after rebuilding.

Or compile and run it straight from the terminal:

```bash
swiftc Sources/*.swift -o WipeLock
./WipeLock
```

Pass a number to change the auto unlock time, e.g. `./WipeLock 5` for 5 minutes, or `./WipeLock --help` for usage. Run this way, macOS asks for Accessibility access for your terminal app instead: turn it on in System Settings > Privacy & Security > Accessibility, then run it again. A bare binary has no app bundle to load Fredoka from, so its lock screen uses SF Rounded instead.

## How to Use

- Open it, wait for the duck to appear, then clean
- Press Cmd + Shift + U to unlock
- If you forget the shortcut, it unlocks itself when the timer runs out

## License

MIT, see [LICENSE](LICENSE). The Fredoka font is under the SIL Open Font License, see [Resources/OFL.txt](Resources/OFL.txt).
