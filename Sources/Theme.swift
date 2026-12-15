import Cocoa

// MARK: - Theme (a car wash at night: deep ink, bubblegum suds, one rubber duck)

extension NSColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: alpha)
    }
}

enum Palette {
    static let background = NSColor(hex: 0x120E33)
    static let backgroundTop = NSColor(hex: 0x18124D)
    static let deep = NSColor(hex: 0x0B0824)
    static let surface = NSColor(hex: 0x1E1757)
    static let line = NSColor(hex: 0x3A2F8F)
    static let text = NSColor(hex: 0xF6F3FF)
    static let body = NSColor(hex: 0xC9C3F0)
    static let muted = NSColor(hex: 0x9A91D6)
    static let aqua = NSColor(hex: 0x45ECDF)
    static let aquaEdge = NSColor(hex: 0x179C93)
    static let violet = NSColor(hex: 0xA68BFF)
    static let pink = NSColor(hex: 0xFF5CAD)
    static let yellow = NSColor(hex: 0xFFD447)
    static let keycap = NSColor(hex: 0x2B2275)
    static let keycapBorder = NSColor(hex: 0x4A3FB0)
}

// Fredoka ships inside WipeLock.app. A bare `swiftc` build has no bundle to load it from,
// so it falls back to SF Rounded, which has the same friendly shape.
private let hasFredoka: Bool = {
    guard let url = Bundle.main.url(forResource: "Fredoka", withExtension: "ttf") else { return false }
    return CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
}()

func displayFont(_ size: CGFloat, _ weight: NSFont.Weight) -> NSFont {
    if hasFredoka {
        let name = weight.rawValue >= NSFont.Weight.bold.rawValue ? "Fredoka-Bold"
            : weight.rawValue >= NSFont.Weight.semibold.rawValue ? "Fredoka-SemiBold" : "Fredoka-Medium"
        if let font = NSFont(name: name, size: size) { return font }
    }
    let base = NSFont.systemFont(ofSize: size, weight: weight == .bold ? .heavy : weight)
    guard let descriptor = base.fontDescriptor.withDesign(.rounded) else { return base }
    return NSFont(descriptor: descriptor, size: size) ?? base
}

func bodyFont(_ size: CGFloat, _ weight: NSFont.Weight = .regular) -> NSFont {
    NSFont.systemFont(ofSize: size, weight: weight)
}

func makeLabel(_ text: String, font: NSFont, color: NSColor, tracking: CGFloat = 0) -> NSTextField {
    let label = NSTextField(labelWithString: text)
    label.font = font
    label.textColor = color
    label.translatesAutoresizingMaskIntoConstraints = false
    if tracking != 0 {
        label.attributedStringValue = NSAttributedString(string: text, attributes: [
            .font: font, .foregroundColor: color, .kern: tracking,
        ])
    }
    return label
}

// The outline of a string, so it can be filled and stroked like any other shape.
// Each run keeps its own font, so symbols like ⌘ fall back to a font that has them.
func textPath(_ string: String, font: NSFont) -> CGPath {
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: string, attributes: [.font: font]))
    let path = CGMutablePath()
    for run in CTLineGetGlyphRuns(line) as! [CTRun] {
        let attributes = CTRunGetAttributes(run) as NSDictionary
        let runFont = attributes[kCTFontAttributeName] as! CTFont
        for index in 0..<CTRunGetGlyphCount(run) {
            var glyph = CGGlyph()
            var position = CGPoint.zero
            CTRunGetGlyphs(run, CFRange(location: index, length: 1), &glyph)
            CTRunGetPositions(run, CFRange(location: index, length: 1), &position)
            if let outline = CTFontCreatePathForGlyph(runFont, glyph, nil) {
                path.addPath(outline, transform: CGAffineTransform(translationX: position.x, y: position.y))
            }
        }
    }
    // Centre it on the origin so callers can drop it anywhere
    let box = path.boundingBoxOfPath
    var centre = CGAffineTransform(translationX: -box.midX, y: -box.midY)
    return path.copy(using: &centre) ?? path
}

func formatTime(_ seconds: Int) -> String {
    String(format: "%d:%02d", seconds / 60, seconds % 60)
}
