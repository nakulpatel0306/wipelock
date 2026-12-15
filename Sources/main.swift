// WipeLock — locks your Mac's keyboard and trackpad so you can clean them.
//
// Unlock:        Cmd + Shift + U
// Safety net:    auto-unlocks after 10 minutes (change it by passing minutes, e.g. `./WipeLock 5`)
//
// Build & run (needs Xcode Command Line Tools: `xcode-select --install`):
//   swiftc Sources/*.swift -o WipeLock
//   ./WipeLock
// or build the app with `scripts/build.sh`.
//
// First run: macOS will ask you to give your terminal app (or WipeLock.app) Accessibility access
// (System Settings > Privacy & Security > Accessibility). Turn it on, then run again.

import Cocoa

let arguments = Array(CommandLine.arguments.dropFirst())
if arguments.contains("-h") || arguments.contains("--help") {
    report(usage)
    exit(0)
}

let minutes: Double
if let arg = arguments.first {
    guard let value = Double(arg), value > 0 else {
        report("\"\(arg)\" isn't a number of minutes. Try something like `WipeLock 5`.\n\n\(usage)")
        exit(1)
    }
    minutes = value
} else {
    minutes = defaultMinutes
}
totalSeconds = max(1, Int((minutes * 60).rounded()))
secondsLeft = totalSeconds

guard hasAccessibilityAccess() else { exit(1) }

guard startEventTap() else {
    report("Couldn't start the input block. Double check Accessibility access and try again.")
    exit(1)
}

// MARK: - Fullscreen cover on every display

let app = NSApplication.shared
app.setActivationPolicy(.regular)

for screen in NSScreen.screens {
    let window = CoverWindow(contentRect: screen.frame, styleMask: .borderless,
                             backing: .buffered, defer: false, screen: screen)
    window.level = .screenSaver
    window.backgroundColor = Palette.background
    window.isOpaque = true
    window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
    window.setFrame(screen.frame, display: true)

    let cover = CoverView(frame: NSRect(origin: .zero, size: screen.frame.size))
    window.contentView = cover
    window.alphaValue = 0
    window.makeKeyAndOrderFront(nil)
    windows.append(window)
    covers.append(cover)
}

refresh()
app.activate(ignoringOtherApps: true)
app.presentationOptions = [.hideDock, .hideMenuBar, .disableProcessSwitching,
                           .disableForceQuit, .disableSessionTermination,
                           .disableHideApplication, .disableAppleMenu]
NSCursor.hide()

NSAnimationContext.runAnimationGroup { context in
    context.duration = reduceMotion ? 0 : 0.35
    windows.forEach { $0.animator().alphaValue = 1 }
}
covers.forEach { $0.layoutSubtreeIfNeeded(); $0.startWash() }

// MARK: - Safety-net countdown

Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
    secondsLeft -= 1
    refresh()
    if secondsLeft <= 0 { finish(timedOut: true) }
}

print("Locked. Press Cmd + Shift + U to unlock, or wait \(formatTime(totalSeconds)) for it to unlock on its own.")
app.run()
