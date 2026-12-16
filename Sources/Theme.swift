import Cocoa

// MARK: - Theme (anodised aluminium, a black dot-matrix display and one signal orange, like the website)

extension NSColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: alpha)
    }
}

enum Palette {
    static let field = NSColor(hex: 0xD6D6D1)
    static let panel = NSColor(hex: 0xE9E9E5)
    static let panelHighlight = NSColor(hex: 0xF4F4F1)
    static let groove = NSColor(hex: 0xBDBDB7)
    static let edge = NSColor(hex: 0xA8A8A2)
    static let ink = NSColor(hex: 0x141414)
    static let inkMuted = NSColor(hex: 0x4A4A46)
    static let orange = NSColor(hex: 0xFF4F00)
    static let orangeDeep = NSColor(hex: 0xC73C00)
    static let lcd = NSColor(hex: 0x0D0E0D)
    static let lcdLit = NSColor(hex: 0xECECE6)
    static let lcdDim = NSColor(hex: 0x8A8B85)
    static let lcdUnlit = NSColor(hex: 0x23241F)
}

// Hanken Grotesk and Doto ship inside WipeLock.app as variable fonts. A bare `swiftc` build has
// no bundle to load them from, so it falls back to SF Pro and SF Mono.
// Returns the family name the file registers under, which isn't always the file's name
// (the Doto build is called "Doto Black")
private func registerFont(_ name: String) -> String? {
    guard let url = Bundle.main.url(forResource: name, withExtension: "ttf"),
          CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil),
          let descriptor = (CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor])?.first
    else { return nil }
    return CTFontDescriptorCopyAttribute(descriptor, kCTFontFamilyNameAttribute) as? String
}

private let hanken = registerFont("HankenGrotesk")
private let doto = registerFont("Doto")

// Both fonts have one weight axis, set directly so any weight the website uses is available
private func variableFont(_ family: String, size: CGFloat, weight: CGFloat) -> NSFont? {
    let wght = 0x7767_6874 // 'wght'
    let descriptor = CTFontDescriptorCreateWithAttributes([
        kCTFontFamilyNameAttribute: family,
        kCTFontVariationAttribute: [wght: weight],
    ] as CFDictionary)
    let font = CTFontCreateWithFontDescriptor(descriptor, size, nil) as NSFont
    return font.familyName == family ? font : nil
}

// Weights are CSS numbers (400 regular, 600 semibold, 800 extrabold) to match DESIGN.md
func textFont(_ size: CGFloat, _ weight: CGFloat = 400) -> NSFont {
    if let hanken, let font = variableFont(hanken, size: size, weight: weight) { return font }
    return NSFont.systemFont(ofSize: size, weight: systemWeight(weight))
}

// The dot-matrix face on the display
func dotFont(_ size: CGFloat, _ weight: CGFloat = 800) -> NSFont {
    if let doto, let font = variableFont(doto, size: size, weight: weight) { return font }
    return NSFont.monospacedSystemFont(ofSize: size * 0.9, weight: systemWeight(weight))
}

private func systemWeight(_ weight: CGFloat) -> NSFont.Weight {
    switch weight {
    case ..<450: return .regular
    case ..<550: return .medium
    case ..<650: return .semibold
    case ..<750: return .bold
    default: return .heavy
    }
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

// The outline of a string, so it can be filled like any other shape.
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

// A number in the dot face. Doto's own colon reads as a dagger at display sizes,
// so the separator is set in the text face, as on the website.
func dotNumber(_ text: String, size: CGFloat, color: NSColor = Palette.lcdLit) -> NSAttributedString {
    let result = NSMutableAttributedString()
    for character in text {
        let isColon = character == ":"
        result.append(NSAttributedString(string: String(character), attributes: [
            .font: isColon ? textFont(size * 0.9, 700) : dotFont(size),
            .foregroundColor: color,
            .kern: isColon ? size * 0.04 : 0,
        ]))
    }
    return result
}
