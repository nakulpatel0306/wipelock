import Cocoa

// MARK: - State (globals so the C event-tap callback can reach them)

// Both are set from the command line before the lock starts
var totalSeconds = Int(defaultMinutes * 60)
var secondsLeft = totalSeconds

var tap: CFMachPort?
var blockedCount = 0
var windows: [CoverWindow] = []
var covers: [CoverView] = []
var finished = false

func refresh() {
    covers.forEach { $0.update(secondsLeft: secondsLeft, blockedCount: blockedCount) }
}

func finish(timedOut: Bool) {
    guard !finished else { return }
    finished = true
    if let t = tap { CGEvent.tapEnable(tap: t, enable: false) }
    covers.forEach { $0.showFinish(timedOut: timedOut, seconds: totalSeconds - secondsLeft, blockedCount: blockedCount) }

    // The finish card gets a moment on screen before the cover fades away
    DispatchQueue.main.asyncAfter(deadline: .now() + CoverView.finishHold) {
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = reduceMotion ? 0 : 0.45
            windows.forEach { $0.animator().alphaValue = 0 }
        }, completionHandler: {
            NSCursor.unhide()
            let elapsed = formatTime(totalSeconds - secondsLeft)
            let inputs = blockedCount == 1 ? "1 input" : "\(blockedCount) inputs"
            print(timedOut ? "Time's up. Unlocked after \(elapsed) with \(inputs) blocked."
                           : "Unlocked after \(elapsed) with \(inputs) blocked.")
            NSApp.terminate(nil)
        })
    }
}

// MARK: - Event tap (swallows every key, click, scroll, gesture)

private let callback: CGEventTapCallBack = { _, type, event, _ in
    // macOS can switch a tap off if it thinks it's stuck; switch it right back on
    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
        if let t = tap { CGEvent.tapEnable(tap: t, enable: true) }
        return nil
    }

    var caught: CaughtInput?
    switch type {
    case .flagsChanged:
        covers.forEach { $0.showModifiers(event.flags) }
    case .keyDown:
        let code = event.getIntegerValueField(.keyboardEventKeycode)
        if code == unlockKeyCode && event.flags.contains(.maskCommand) && event.flags.contains(.maskShift) {
            DispatchQueue.main.async { finish(timedOut: false) }
            return nil
        }
        // Holding a key down repeats it; count the press once
        if event.getIntegerValueField(.keyboardEventAutorepeat) == 0 { caught = .key(keyLabel(for: event)) }
    case .leftMouseDown, .rightMouseDown, .otherMouseDown:
        caught = .click(right: type == .rightMouseDown)
    case .scrollWheel:
        // One swipe sends dozens of scroll events; only the first one counts
        if event.getIntegerValueField(.scrollWheelEventScrollPhase) == 1 { caught = .scroll }
    default:
        break
    }

    if let input = caught {
        blockedCount += 1
        refresh()
        covers.forEach { $0.react(to: input) }
    }
    return nil // nil = event is dropped
}

// Key down/up, modifier changes, all mouse buttons, movement, drags,
// scroll, media/brightness keys (14) and trackpad gestures (29).
private let eventTypes: [UInt64] = [1, 2, 3, 4, 5, 6, 7, 10, 11, 12, 14, 22, 25, 26, 27, 29]
private let mask = eventTypes.reduce(CGEventMask(0)) { $0 | (CGEventMask(1) << $1) }

func startEventTap() -> Bool {
    tap = CGEvent.tapCreate(tap: .cghidEventTap, place: .headInsertEventTap,
                            options: .defaultTap, eventsOfInterest: mask,
                            callback: callback, userInfo: nil)
        ?? CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap,
                             options: .defaultTap, eventsOfInterest: mask,
                             callback: callback, userInfo: nil)
    guard let eventTap = tap else { return false }

    let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, eventTap, 0)
    CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
    CGEvent.tapEnable(tap: eventTap, enable: true)
    return true
}
