// Turns the artwork in Resources/icon.png into every size macOS wants and writes an .iconset.
// The art is a rounded tile already, so it's placed on Apple's icon grid with a soft shadow:
//   swiftc scripts/make-icon.swift -o build/make-icon
//   build/make-icon Resources/icon.png <output.iconset>
import AppKit

let art = NSImage(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))!
let output = URL(fileURLWithPath: CommandLine.arguments[2])
try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)

func draw(size: CGFloat) -> NSBitmapImageRep {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size), pixelsHigh: Int(size), bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                               bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    NSGraphicsContext.current?.imageInterpolation = .high
    let s = size / 1024

    // macOS icon grid: an 824pt tile centred in 1024, sitting on a soft shadow
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.3)
    shadow.shadowBlurRadius = 20 * s
    shadow.shadowOffset = NSSize(width: 0, height: -10 * s)
    shadow.set()
    art.draw(in: NSRect(x: 100 * s, y: 100 * s, width: 824 * s, height: 824 * s))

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
