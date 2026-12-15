import Cocoa
import ApplicationServices

// MARK: - Permission check

private let promptKey = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
private let accessibilitySettings =
    URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!

// The event tap only works with Accessibility access. Without it, say how to turn it on.
func hasAccessibilityAccess() -> Bool {
    guard launchedAsApp else {
        if AXIsProcessTrustedWithOptions([promptKey: true] as CFDictionary) { return true }
        print("""
        WipeLock needs Accessibility access to block input.
        Go to System Settings > Privacy & Security > Accessibility,
        turn on your terminal app (Terminal, Ghostty, iTerm, etc.), then run this again.
        """)
        return false
    }

    if AXIsProcessTrusted() { return true }
    if runAlert(accessibilityAlert()) == .alertFirstButtonReturn {
        // Asking with the prompt option is what adds WipeLock to the Accessibility list,
        // so all that's left is switching it on
        AXIsProcessTrustedWithOptions([promptKey: true] as CFDictionary)
        NSWorkspace.shared.open(accessibilitySettings)
    }
    return false
}

func accessibilityAlert() -> NSAlert {
    let alert = NSAlert()
    alert.messageText = "WipeLock needs Accessibility access"
    // An ad-hoc signed app counts as a new app after every update, so an old switch can be on
    // and still not work. Removing and re-adding it is the fix.
    alert.informativeText = """
    That's what lets it block the keyboard and trackpad. Switch on WipeLock in \
    Privacy & Security > Accessibility, then open it again.

    Already on? WipeLock was probably updated. Select it, remove it with the minus button, \
    then open WipeLock again to add it back.
    """
    alert.addButton(withTitle: "Open System Settings")
    alert.addButton(withTitle: "Quit")
    return alert
}
