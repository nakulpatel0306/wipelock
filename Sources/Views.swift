import Cocoa

// MARK: - Pieces

// A keycap with a legend in the top corner and a side it presses down into
final class Keycap: NSView {
    enum Finish { case orange, dark, light }
    private static let travel: CGFloat = 6

    private let side = CALayer()
    private let face = CALayer()
    private let shine = CALayer()

    var isDown = false { didSet { if isDown != oldValue { applyPress() } } }

    init(_ legend: String, sub: String? = nil, finish: Finish) {
        super.init(frame: .zero)
        wantsLayer = true
        translatesAutoresizingMaskIntoConstraints = false
        widthAnchor.constraint(equalToConstant: 106).isActive = true
        heightAnchor.constraint(equalToConstant: 100 + Self.travel).isActive = true

        let (cap, edge, ink): (NSColor, NSColor, NSColor) = switch finish {
        case .orange: (Palette.orange, Palette.orangeDeep, Palette.ink)
        case .dark: (NSColor(hex: 0x2E2E2C), NSColor(hex: 0x121211), Palette.panelHighlight)
        case .light: (NSColor(hex: 0xFBFBF8), NSColor(hex: 0xB8B8B2), Palette.ink)
        }
        for part in [side, face] { part.cornerRadius = 16 }
        side.backgroundColor = edge.cgColor
        side.shadowColor = Palette.ink.cgColor
        side.shadowOpacity = 0.35
        side.shadowRadius = 10
        side.shadowOffset = CGSize(width: 0, height: -6)
        face.backgroundColor = cap.cgColor
        face.masksToBounds = true
        shine.backgroundColor = NSColor.white.withAlphaComponent(0.55).cgColor
        face.addSublayer(shine)

        face.addSublayer(glyph(legend, font: textFont(36, 600), color: ink, corner: .top))
        if let sub { face.addSublayer(glyph(sub, font: textFont(14, 650), color: ink.withAlphaComponent(0.8), corner: .bottom)) }
        layer?.addSublayer(side)
        layer?.addSublayer(face)
    }

    required init?(coder: NSCoder) { fatalError() }

    private enum Corner { case top, bottom }

    // Legends sit in the corner the way they do on real caps, not in the middle
    private func glyph(_ text: String, font: NSFont, color: NSColor, corner: Corner) -> CAShapeLayer {
        let shape = CAShapeLayer()
        let path = textPath(text, font: font)
        let box = path.boundingBoxOfPath
        shape.path = path
        shape.fillColor = color.cgColor
        shape.name = corner == .top ? "legend" : "sub"
        shape.bounds = box
        shape.anchorPoint = CGPoint(x: 0, y: corner == .top ? 1 : 0)
        return shape
    }

    override func layout() {
        super.layout()
        withoutAnimation {
            let size = CGSize(width: bounds.width, height: bounds.height - Self.travel)
            side.frame = CGRect(origin: .zero, size: size)
            face.bounds = CGRect(origin: .zero, size: size)
            shine.frame = CGRect(x: 0, y: size.height - 1, width: size.width, height: 1)
            for part in face.sublayers ?? [] {
                if part.name == "legend" { part.position = CGPoint(x: 14, y: size.height - 13) }
                if part.name == "sub" { part.position = CGPoint(x: 14, y: 14) }
            }
            face.position = facePosition
        }
    }

    private var facePosition: CGPoint {
        CGPoint(x: bounds.midX, y: (bounds.height - Self.travel) / 2 + (isDown ? 1 : Self.travel))
    }

    private func applyPress() {
        CATransaction.begin()
        CATransaction.setAnimationDuration(reduceMotion ? 0 : 0.09)
        face.position = facePosition
        side.shadowOpacity = isDown ? 0.2 : 0.35
        CATransaction.commit()
    }
}

// WipeLock's mark, the same keycap-on-a-tile as the website's favicon, built on its 48pt grid
func markLayer(size: CGFloat) -> CALayer {
    let scale = size / 48
    let mark = CALayer()
    mark.bounds = CGRect(x: 0, y: 0, width: size, height: size)
    // The SVG counts y from the top, a layer from the bottom
    func part(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat, radius: CGFloat, colour: NSColor) {
        let layer = CALayer()
        layer.frame = CGRect(x: x * scale, y: (48 - y - height) * scale, width: width * scale, height: height * scale)
        layer.cornerRadius = radius * scale
        layer.backgroundColor = colour.cgColor
        mark.addSublayer(layer)
    }
    part(0, 0, 48, 48, radius: 11, colour: Palette.ink)
    part(9, 10, 30, 29, radius: 6, colour: NSColor(hex: 0x8E8E88))
    part(9, 8, 30, 26, radius: 6, colour: NSColor(hex: 0xECECEA))
    part(13.1, 12.1, 6.8, 6.8, radius: 3.4, colour: Palette.orange)
    return mark
}

private final class LayerView: NSView {
    init(_ content: CALayer) {
        super.init(frame: .zero)
        wantsLayer = true
        translatesAutoresizingMaskIntoConstraints = false
        widthAnchor.constraint(equalToConstant: content.bounds.width).isActive = true
        heightAnchor.constraint(equalToConstant: content.bounds.height).isActive = true
        content.anchorPoint = .zero
        content.position = .zero
        layer?.addSublayer(content)
    }

    required init?(coder: NSCoder) { fatalError() }
}

// The light that says the panel is catching input
final class StatusLight: NSView {
    private let led = CALayer()
    private let label = makeLabel("Catching input", font: textFont(16, 600), color: Palette.ink)

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        translatesAutoresizingMaskIntoConstraints = false
        led.frame = CGRect(x: 0, y: 0, width: 12, height: 12)
        led.cornerRadius = 6
        led.borderWidth = 2.5
        led.shadowOffset = .zero
        led.shadowRadius = 5
        led.shadowOpacity = 1
        layer?.addSublayer(led)
        addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            label.trailingAnchor.constraint(equalTo: trailingAnchor),
            label.topAnchor.constraint(equalTo: topAnchor),
            label.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
        setLit(true)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        withoutAnimation { led.position = CGPoint(x: 6, y: bounds.midY) }
    }

    func setLit(_ lit: Bool) {
        led.backgroundColor = (lit ? Palette.orange : NSColor(hex: 0x6C6C67)).cgColor
        led.borderColor = (lit ? Palette.orange.withAlphaComponent(0.25) : Palette.ink.withAlphaComponent(0.08)).cgColor
        led.shadowColor = (lit ? Palette.orange.withAlphaComponent(0.55) : NSColor.clear).cgColor
        label.stringValue = lit ? "Catching input" : "Unlocked"
    }
}

// MARK: - The panel: an aluminium faceplate with the display, three keycaps and the unlock hint

final class Panel: NSView {
    let display = Display()
    let status = StatusLight()
    let command = Keycap("⌘", sub: "command", finish: .orange)
    let shift = Keycap("⇧", sub: "shift", finish: .dark)
    let letter = Keycap("U", finish: .light)
    private let heading = makeLabel("Keyboard and trackpad locked", font: textFont(19, 700), color: Palette.ink, tracking: -0.2)
    private let hint = makeLabel("Press ⌘ ⇧ U to unlock", font: textFont(17, 500), color: Palette.inkMuted)
    private let screws = (0..<4).map { _ in CALayer() }

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        translatesAutoresizingMaskIntoConstraints = false
        layer?.backgroundColor = Palette.panel.cgColor
        layer?.cornerRadius = 34
        layer?.borderWidth = 1
        layer?.borderColor = Palette.edge.cgColor
        layer?.shadowColor = Palette.ink.cgColor
        layer?.shadowOpacity = 0.4
        layer?.shadowRadius = 36
        layer?.shadowOffset = CGSize(width: 0, height: -30)

        for screw in screws {
            screw.bounds = CGRect(x: 0, y: 0, width: 9, height: 9)
            screw.cornerRadius = 4.5
            screw.backgroundColor = Palette.groove.cgColor
            screw.borderWidth = 1
            screw.borderColor = Palette.edge.cgColor
            layer?.addSublayer(screw)
        }

        // The display sits in a machined groove with a bright lip under it
        let lip = NSView()
        let groove = NSView()
        for (view, colour, radius) in [(lip, NSColor.white, 23.0), (groove, Palette.groove, 22.0)] {
            view.wantsLayer = true
            view.layer?.backgroundColor = colour.cgColor
            view.layer?.cornerRadius = radius
            view.translatesAutoresizingMaskIntoConstraints = false
        }

        let keys = NSStackView(views: [command, shift, letter])
        keys.spacing = 14
        let words = NSStackView(views: [heading, hint])
        words.orientation = .vertical
        words.alignment = .trailing
        words.spacing = 6
        let controls = NSStackView(views: [keys, words])
        controls.alignment = .bottom
        controls.distribution = .equalSpacing
        controls.translatesAutoresizingMaskIntoConstraints = false

        [status, lip, groove, display, controls].forEach(addSubview)
        NSLayoutConstraint.activate([
            widthAnchor.constraint(equalToConstant: 940),
            status.topAnchor.constraint(equalTo: topAnchor, constant: 26),
            status.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 40),

            display.topAnchor.constraint(equalTo: status.bottomAnchor, constant: 22),
            display.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 34),
            display.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -34),
            display.heightAnchor.constraint(equalToConstant: 340),
            groove.leadingAnchor.constraint(equalTo: display.leadingAnchor, constant: -4),
            groove.trailingAnchor.constraint(equalTo: display.trailingAnchor, constant: 4),
            groove.topAnchor.constraint(equalTo: display.topAnchor, constant: -4),
            groove.bottomAnchor.constraint(equalTo: display.bottomAnchor, constant: 4),
            lip.leadingAnchor.constraint(equalTo: groove.leadingAnchor, constant: -1),
            lip.trailingAnchor.constraint(equalTo: groove.trailingAnchor, constant: 1),
            lip.topAnchor.constraint(equalTo: groove.topAnchor),
            lip.bottomAnchor.constraint(equalTo: groove.bottomAnchor, constant: 2),

            controls.topAnchor.constraint(equalTo: display.bottomAnchor, constant: 30),
            controls.leadingAnchor.constraint(equalTo: display.leadingAnchor, constant: 2),
            controls.trailingAnchor.constraint(equalTo: display.trailingAnchor, constant: -6),
            controls.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -32),
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func showUnlocked() {
        status.setLit(false)
        heading.stringValue = "Keyboard and trackpad unlocked"
        hint.stringValue = "Closing in a moment"
    }

    override func layout() {
        super.layout()
        withoutAnimation {
            let inset: CGFloat = 16
            let corners = [CGPoint(x: inset, y: inset), CGPoint(x: bounds.width - inset, y: inset),
                           CGPoint(x: inset, y: bounds.height - inset), CGPoint(x: bounds.width - inset, y: bounds.height - inset)]
            zip(screws, corners).forEach { $0.position = $1 }
            layer?.shadowPath = CGPath(roundedRect: bounds, cornerWidth: 34, cornerHeight: 34, transform: nil)
        }
    }
}

// MARK: - The cover

final class CoverView: NSView {
    // How long the report stays up before the cover fades: the wipe, then a moment to read it
    static let finishHold: TimeInterval = reduceMotion ? 1.6 : 2.4

    private let panel = Panel()

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.backgroundColor = Palette.field.cgColor

        let brand = NSStackView(views: [LayerView(markLayer(size: 34)),
                                        makeLabel("WipeLock", font: textFont(22, 750), color: Palette.ink, tracking: -0.44)])
        brand.spacing = 12
        brand.translatesAutoresizingMaskIntoConstraints = false
        let safety = makeLabel("Unlocks on its own when the timer runs out", font: textFont(16, 500), color: Palette.inkMuted)

        [brand, safety, panel].forEach(addSubview)
        NSLayoutConstraint.activate([
            brand.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 48),
            brand.topAnchor.constraint(equalTo: topAnchor, constant: 40),
            panel.centerXAnchor.constraint(equalTo: centerXAnchor),
            panel.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -8),
            safety.centerXAnchor.constraint(equalTo: centerXAnchor),
            safety.topAnchor.constraint(equalTo: panel.bottomAnchor, constant: 36),
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func update(secondsLeft: Int, blockedCount: Int) {
        panel.display.update(secondsLeft: secondsLeft, blockedCount: blockedCount)
    }

    func showModifiers(_ flags: CGEventFlags) {
        panel.command.isDown = flags.contains(.maskCommand)
        panel.shift.isDown = flags.contains(.maskShift)
    }

    func react(to input: CaughtInput) {
        switch input {
        case .key(let label): panel.display.log.add(label)
        case .click(let right): panel.display.log.add(right ? "Right" : "Click", pointer: true)
        case .scroll: panel.display.log.add("Scroll", pointer: true)
        }
    }

    func showFinish(timedOut: Bool, seconds: Int, blockedCount: Int) {
        panel.letter.isDown = !timedOut
        panel.showUnlocked()
        panel.display.showReport(timedOut: timedOut, seconds: seconds, blockedCount: blockedCount)
    }
}

final class CoverWindow: NSWindow {
    override var canBecomeKey: Bool { true }
}
