// Draws the app icon, the keycap mark from the website's favicon, at every size macOS wants
// and writes an .iconset:
//   swiftc scripts/make-icon.swift -o build/make-icon
//   build/make-icon <output.iconset>
import AppKit

let output = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)

func colour(_ hex: UInt32) -> NSColor {
    NSColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
}

func draw(size: CGFloat) -> NSBitmapImageRep {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size), pixelsHigh: Int(size), bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                               bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let s = size / 1024

    // macOS icon grid: an 824pt tile centred in 1024, sitting on a soft shadow.
    // The favicon's 48pt grid maps onto the tile, counting y from the top like the SVG.
    let unit = 824 * s / 48
    func rect(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) -> NSRect {
        NSRect(x: 100 * s + x * unit, y: 100 * s + (48 - y - height) * unit, width: width * unit, height: height * unit)
    }

    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.3)
    shadow.shadowBlurRadius = 20 * s
    shadow.shadowOffset = NSSize(width: 0, height: -10 * s)
    shadow.set()
    colour(0x141414).setFill()
    NSBezierPath(roundedRect: rect(0, 0, 48, 48), xRadius: 185 * s, yRadius: 185 * s).fill()
    NSGraphicsContext.restoreGraphicsState()

    // The keycap: its side, then a face lit a little brighter at the top, then the orange light
    colour(0x8E8E88).setFill()
    NSBezierPath(roundedRect: rect(9, 10, 30, 29), xRadius: 6 * unit, yRadius: 6 * unit).fill()
    NSGradient(starting: colour(0xF6F6F3), ending: colour(0xE2E2DE))!
        .draw(in: NSBezierPath(roundedRect: rect(9, 8, 30, 26), xRadius: 6 * unit, yRadius: 6 * unit), angle: -90)
    colour(0xFF4F00).setFill()
    NSBezierPath(ovalIn: rect(13.1, 12.1, 6.8, 6.8)).fill()

    NSGraphicsContext.restoreGraphicsState()
    return rep
}

for base in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let name = scale == 1 ? "icon_\(base)x\(base).png" : "icon_\(base)x\(base)@2x.png"
        let png = draw(size: CGFloat(base * scale)).representation(using: .png, properties: [:])!
        try png.write(to: output.appendingPathComponent(name))
    }
}
