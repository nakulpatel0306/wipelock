// Draws the WipeLock app icon at every size macOS wants and writes an .iconset.
// It borrows the duck and soap bubble from the app itself, so build it together with them:
//   swiftc -parse-as-library scripts/make-icon.swift Sources/{Duck,Effects,Theme,Settings}.swift -o build/make-icon
//   build/make-icon <output.iconset>
import AppKit

@main
enum MakeIcon {
    static func main() throws {
        let output = URL(fileURLWithPath: CommandLine.arguments[1])
        try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
        for base in [16, 32, 128, 256, 512] {
            for scale in [1, 2] {
                let name = scale == 1 ? "icon_\(base)x\(base).png" : "icon_\(base)x\(base)@2x.png"
                let png = draw(size: CGFloat(base * scale)).representation(using: .png, properties: [:])!
                try png.write(to: output.appendingPathComponent(name))
            }
        }
    }

    static func draw(size: CGFloat) -> NSBitmapImageRep {
        let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size), pixelsHigh: Int(size), bitsPerSample: 8,
                                   samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                                   bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        let context = NSGraphicsContext.current!.cgContext
        let s = size / 1024

        // macOS icon grid: an 824pt rounded square centred in 1024
        let tile = NSRect(x: 100 * s, y: 100 * s, width: 824 * s, height: 824 * s)
        let tilePath = NSBezierPath(roundedRect: tile, xRadius: 185 * s, yRadius: 185 * s)
        NSGraphicsContext.current?.saveGraphicsState()
        let shadow = NSShadow()
        shadow.shadowColor = NSColor.black.withAlphaComponent(0.3)
        shadow.shadowBlurRadius = 20 * s
        shadow.shadowOffset = NSSize(width: 0, height: -10 * s)
        shadow.set()
        Palette.background.setFill()
        tilePath.fill()
        NSGraphicsContext.current?.restoreGraphicsState()

        // The lock screen's night sky: ink fading up to violet, with a pink and an aqua glow
        NSGraphicsContext.current?.saveGraphicsState()
        tilePath.addClip()
        NSGradient(colors: [Palette.background, NSColor(hex: 0x2A1E78)])!.draw(in: tilePath, angle: -90)
        NSGradient(colors: [Palette.pink.withAlphaComponent(0.35), Palette.pink.withAlphaComponent(0)])!
            .draw(fromCenter: NSPoint(x: tile.minX + 120 * s, y: tile.maxY - 100 * s), radius: 0,
                  toCenter: NSPoint(x: tile.minX + 120 * s, y: tile.maxY - 100 * s), radius: 520 * s, options: [])
        NSGradient(colors: [Palette.aqua.withAlphaComponent(0.25), Palette.aqua.withAlphaComponent(0)])!
            .draw(fromCenter: NSPoint(x: tile.maxX - 90 * s, y: tile.minY + 160 * s), radius: 0,
                  toCenter: NSPoint(x: tile.maxX - 90 * s, y: tile.minY + 160 * s), radius: 460 * s, options: [])

        // Soap bubbles drifting up behind the duck
        for (x, y, r) in [(245, 690, 92), (770, 745, 60), (862, 420, 34), (168, 480, 26)] as [(CGFloat, CGFloat, CGFloat)] {
            context.draw(bubbleImage, in: CGRect(x: (x - r) * s, y: (y - r) * s, width: 2 * r * s, height: 2 * r * s))
        }
        NSGraphicsContext.current?.restoreGraphicsState()

        // The duck, big, in its suds. Bare `swiftc` builds read it from Resources/, so build.sh runs this from the repo root
        let duckSize = 800 * s
        context.draw(duckImage!, in: CGRect(x: 512 * s - duckSize / 2, y: 512 * s - duckSize / 2 - 6 * s, width: duckSize, height: duckSize))

        NSGraphicsContext.restoreGraphicsState()
        return rep
    }
}
