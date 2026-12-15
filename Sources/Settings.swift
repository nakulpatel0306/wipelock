import Cocoa

// MARK: - Settings

let usage = """
Usage: WipeLock [minutes]

Locks the keyboard and trackpad until you press Cmd + Shift + U.
Unlocks on its own after 10 minutes, or after [minutes] if you pass a number.
"""

let defaultMinutes: Double = 10
let unlockKeyCode: Int64 = 32 // the "U" key
let reduceMotion = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion

// Opened from Finder or the Dock there's no terminal to read what gets printed,
// so messages become alerts. Running it from a terminal (TERM is set) still prints.
let launchedAsApp = Bundle.main.bundleURL.pathExtension == "app"
    && ProcessInfo.processInfo.environment["TERM"] == nil

// MARK: - Messages

func report(_ message: String) {
    guard launchedAsApp else {
        print(message)
        return
    }
    let alert = NSAlert()
    alert.messageText = "WipeLock"
    alert.informativeText = message
    runAlert(alert)
}

@discardableResult
func runAlert(_ alert: NSAlert) -> NSApplication.ModalResponse {
    // An app opened from Finder isn't frontmost yet, so the alert would open behind other windows
    NSApplication.shared.activate(ignoringOtherApps: true)
    return alert.runModal()
}
