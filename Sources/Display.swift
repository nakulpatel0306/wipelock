import Cocoa

// MARK: - Display (the black dot-matrix screen: what's been blocked, the timer, the clean meter)

enum CaughtInput {
    case key(String)
    case click(right: Bool)
    case scroll
}

private let keyNames: [Int64: String] = [
    36: "⏎", 48: "⇥", 49: "Space", 51: "⌫", 53: "Esc", 117: "⌦", 76: "⏎",
    123: "←", 124: "→", 125: "↓", 126: "↑",
    122: "F1", 120: "F2", 99: "F3", 118: "F4", 96: "F5", 97: "F6",
    98: "F7", 100: "F8", 101: "F9", 109: "F10", 103: "F11", 111: "F12",
]

// What a key's chip says: its letter, or a short name for keys that don't type one
func keyLabel(for event: CGEvent) -> String {
    let code = event.getIntegerValueField(.keyboardEventKeycode)
    if let name = keyNames[code] { return name }
    var length = 0
    var characters = [UniChar](repeating: 0, count: 4)
    event.keyboardGetUnicodeString(maxStringLength: 4, actualStringLength: &length, unicodeString: &characters)
    let typed = String(utf16CodeUnits: characters, count: length).trimmingCharacters(in: .whitespacesAndNewlines.union(.controlCharacters))
    return typed.isEmpty ? "•" : typed.uppercased()
}

// The meter fills over two minutes of cleaning (or the whole timer, if that's shorter),
// and every blocked input counts as two more seconds of wiping
func cleanLevel(elapsed: Int, blocked: Int) -> CGFloat {
    min(1, CGFloat(elapsed + 2 * blocked) / CGFloat(min(totalSeconds, 120)))
}

func percent(_ level: CGFloat) -> String { "\(Int((level * 100).rounded()))%" }

func withoutAnimation(_ changes: () -> Void) {
    CATransaction.begin()
    CATransaction.setDisableActions(true)
    changes()
    CATransaction.commit()
}

private func lcdLabel(_ text: String) -> NSTextField {
    makeLabel(text, font: textFont(15, 600), color: Palette.lcdDim)
}

private func row(_ views: [NSView], alignment: NSLayoutConstraint.Attribute = .firstBaseline) -> NSStackView {
    let stack = NSStackView(views: views)
    stack.alignment = alignment
    stack.translatesAutoresizingMaskIntoConstraints = false
    return stack
}

private func spacer() -> NSView {
    let view = NSView()
    view.setContentHuggingPriority(.init(1), for: .horizontal)
    return view
}

// A label and a dot-face number side by side, for the countdown and the blocked count
final class Readout: NSStackView {
    private let value = makeLabel("", font: dotFont(40), color: Palette.lcdLit)

    init(_ title: String) {
        super.init(frame: .zero)
        alignment = .firstBaseline
        spacing = 12
        translatesAutoresizingMaskIntoConstraints = false
        [lcdLabel(title), value].forEach(addArrangedSubview)
    }

    required init?(coder: NSCoder) { fatalError() }

    func show(_ text: String) { value.attributedStringValue = dotNumber(text, size: 40) }
}

// Twenty segments that light up as the clean level rises, the newest one in orange
final class SegmentMeter: NSView {
    static let count = 20
    private let segments = (0..<SegmentMeter.count).map { _ in CALayer() }

    var level: CGFloat = 0 { didSet { applyLevel() } }

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            widthAnchor.constraint(equalToConstant: CGFloat(Self.count) * 14 - 4),
            heightAnchor.constraint(equalToConstant: 24),
        ])
        for (index, segment) in segments.enumerated() {
            segment.frame = CGRect(x: CGFloat(index) * 14, y: 0, width: 10, height: 24)
            segment.cornerRadius = 2
            layer?.addSublayer(segment)
        }
        withoutAnimation(applyLevel)
    }

    required init?(coder: NSCoder) { fatalError() }

    private func applyLevel() {
        let lit = Int((level * CGFloat(Self.count)).rounded())
        for (index, segment) in segments.enumerated() {
            segment.backgroundColor = (index == lit - 1 ? Palette.orange : index < lit ? Palette.lcdLit : Palette.lcdUnlit).cgColor
        }
    }
}

// Every blocked input drops in on the right as a lit chip; older ones slide off the left
final class InputLog: NSView {
    private static let maxChips = 10
    private static let chipHeight: CGFloat = 74
    private static let gap: CGFloat = 10
    private var chips: [CALayer] = []
    private let strip = CALayer()
    private let fade = CAGradientLayer()
    private let hint = makeLabel("PRESS ANY KEY", font: dotFont(26, 700), color: Palette.lcdDim, tracking: 1)

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        translatesAutoresizingMaskIntoConstraints = false
        heightAnchor.constraint(equalToConstant: 88).isActive = true
        layer?.addSublayer(strip)
        // Chips fade out over the left fifth instead of hitting a hard edge
        fade.colors = [NSColor.clear.cgColor, NSColor.black.cgColor]
        fade.startPoint = CGPoint(x: 0, y: 0.5)
        fade.endPoint = CGPoint(x: 0.22, y: 0.5)
        strip.mask = fade
        addSubview(hint)
        NSLayoutConstraint.activate([
            hint.centerYAnchor.constraint(equalTo: centerYAnchor),
            hint.trailingAnchor.constraint(equalTo: trailingAnchor),
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        withoutAnimation {
            strip.frame = bounds
            fade.frame = bounds
            arrange()
        }
    }

    private func arrange() {
        var right = bounds.width
        for chip in chips.reversed() {
            chip.position = CGPoint(x: right - chip.bounds.width / 2, y: bounds.midY)
            right -= chip.bounds.width + Self.gap
        }
    }

    func add(_ label: String, pointer: Bool = false) {
        hint.isHidden = true
        let isWord = label.count > 2
        let colour = pointer ? Palette.orange : Palette.lcdLit
        let glyphs = textPath(label, font: isWord ? dotFont(24) : dotFont(36))
        let width = max(Self.chipHeight, glyphs.boundingBoxOfPath.width + (isWord ? 36 : 30))

        let chip = CAShapeLayer()
        chip.bounds = CGRect(x: 0, y: 0, width: width, height: Self.chipHeight)
        chip.path = CGPath(roundedRect: chip.bounds.insetBy(dx: 1, dy: 1), cornerWidth: 12, cornerHeight: 12, transform: nil)
        chip.fillColor = nil
        chip.strokeColor = colour.cgColor
        chip.lineWidth = 2
        let text = CAShapeLayer()
        text.path = glyphs
        text.fillColor = colour.cgColor
        text.position = CGPoint(x: width / 2, y: Self.chipHeight / 2)
        chip.addSublayer(text)

        CATransaction.begin()
        CATransaction.setAnimationDuration(reduceMotion ? 0 : 0.38)
        CATransaction.setAnimationTimingFunction(CAMediaTimingFunction(controlPoints: 0.16, 1, 0.3, 1))
        chips.append(chip)
        if chips.count > Self.maxChips { chips.removeFirst().removeFromSuperlayer() }
        arrange()
        CATransaction.commit()

        // The new chip rises into place
        withoutAnimation { strip.addSublayer(chip) }
        chip.position = CGPoint(x: bounds.width - width / 2, y: bounds.midY)
        guard !reduceMotion else { return }
        let rise = CABasicAnimation(keyPath: "transform")
        rise.fromValue = NSValue(caTransform3D: CATransform3DScale(CATransform3DMakeTranslation(0, -30, 0), 0.7, 0.7, 1))
        let appear = CABasicAnimation(keyPath: "opacity")
        appear.fromValue = 0
        let group = CAAnimationGroup()
        group.animations = [rise, appear]
        group.duration = 0.38
        group.timingFunction = CAMediaTimingFunction(controlPoints: 0.16, 1, 0.3, 1)
        chip.add(group, forKey: "in")
    }
}

// What the display shows once it's unlocked
final class ReportFace: NSView {
    private let time = makeLabel("", font: dotFont(46), color: Palette.lcdLit)
    private let blocked = makeLabel("", font: dotFont(46), color: Palette.lcdLit)
    private let clean = makeLabel("", font: dotFont(46), color: Palette.lcdLit)
    private let note = makeLabel("", font: textFont(18, 550), color: Palette.lcdLit)

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.backgroundColor = Palette.lcd.cgColor
        translatesAutoresizingMaskIntoConstraints = false

        let title = makeLabel("UNLOCKED", font: dotFont(66), color: Palette.lcdLit, tracking: 1.3)
        let session = makeLabel("", font: dotFont(40), color: Palette.lcdLit)
        session.attributedStringValue = dotNumber("END", size: 40)
        let sessionStat = row([lcdLabel("Session"), session])
        sessionStat.spacing = 12
        let top = row([title, spacer(), sessionStat])

        let stats = NSStackView(views: [("Time locked", time), ("Inputs blocked", blocked), ("Clean", clean)].map { title, value in
            let stat = NSStackView(views: [lcdLabel(title), value])
            stat.orientation = .vertical
            stat.alignment = .leading
            stat.spacing = 8
            return stat
        })
        stats.distribution = .fillEqually
        stats.alignment = .top
        stats.translatesAutoresizingMaskIntoConstraints = false

        fill(with: [top, stats, note])
    }

    required init?(coder: NSCoder) { fatalError() }

    func show(timedOut: Bool, seconds: Int, blockedCount: Int) {
        time.attributedStringValue = dotNumber(formatTime(seconds), size: 46)
        blocked.attributedStringValue = dotNumber("\(blockedCount)", size: 46)
        clean.attributedStringValue = dotNumber(percent(cleanLevel(elapsed: seconds, blocked: blockedCount)), size: 46)
        note.stringValue = timedOut ? "Time's up, so it unlocked on its own." : "Keyboard and trackpad are yours again."
    }
}

private extension NSView {
    // Rows spread from the top of the display to the bottom, like the website's flex column
    func fill(with rows: [NSView]) {
        let stack = NSStackView(views: rows)
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.distribution = .equalSpacing
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 30),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -30),
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 26),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -26),
        ])
        rows.forEach { $0.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true }
    }
}

final class Display: NSView {
    private static let wipeDuration: CFTimeInterval = 0.9

    let log = InputLog()
    private let countdown = Readout("Auto-unlock")
    private let blocked = Readout("Blocked")
    private let meter = SegmentMeter()
    private let clean = makeLabel("", font: dotFont(40), color: Palette.lcdLit)
    private let report = ReportFace()
    private let grid = CALayer()
    private let innerShadow = CAShapeLayer()

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        translatesAutoresizingMaskIntoConstraints = false
        layer?.backgroundColor = Palette.lcd.cgColor
        layer?.cornerRadius = 18
        layer?.masksToBounds = true

        let title = makeLabel("LOCKED", font: dotFont(66), color: Palette.lcdLit, tracking: 1.3)
        let meterRow = row([lcdLabel("Clean"), meter, clean], alignment: .centerY)
        meterRow.spacing = 14
        meterRow.setCustomSpacing(16, after: meter)
        let lockFace = NSView()
        lockFace.translatesAutoresizingMaskIntoConstraints = false
        lockFace.fill(with: [row([title, spacer(), countdown]), log, row([meterRow, spacer(), blocked], alignment: .centerY)])

        report.isHidden = true
        for face in [lockFace, report] {
            addSubview(face)
            NSLayoutConstraint.activate([
                face.leadingAnchor.constraint(equalTo: leadingAnchor),
                face.trailingAnchor.constraint(equalTo: trailingAnchor),
                face.topAnchor.constraint(equalTo: topAnchor),
                face.bottomAnchor.constraint(equalTo: bottomAnchor),
            ])
        }

        // A faint pixel grid over everything, like an unlit dot-matrix panel
        grid.backgroundColor = NSColor(patternImage: dotPattern()).cgColor
        grid.zPosition = 10
        innerShadow.fillRule = .evenOdd
        innerShadow.fillColor = NSColor.black.cgColor
        innerShadow.shadowColor = NSColor.black.cgColor
        innerShadow.shadowOpacity = 0.8
        innerShadow.shadowRadius = 7
        innerShadow.shadowOffset = CGSize(width: 0, height: -2)
        innerShadow.zPosition = 11
        layer?.addSublayer(grid)
        layer?.addSublayer(innerShadow)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        withoutAnimation {
            grid.frame = bounds
            innerShadow.frame = bounds
            let path = CGMutablePath()
            path.addRect(bounds.insetBy(dx: -40, dy: -40))
            path.addRoundedRect(in: bounds, cornerWidth: 18, cornerHeight: 18)
            innerShadow.path = path
        }
    }

    func update(secondsLeft: Int, blockedCount: Int) {
        let level = cleanLevel(elapsed: totalSeconds - secondsLeft, blocked: blockedCount)
        countdown.show(formatTime(secondsLeft))
        blocked.show(String(format: "%03d", blockedCount))
        clean.attributedStringValue = dotNumber(percent(level), size: 40)
        meter.level = level
    }

    // A rubber wiper blade crosses the display and leaves the report behind it
    func showReport(timedOut: Bool, seconds: Int, blockedCount: Int) {
        report.show(timedOut: timedOut, seconds: seconds, blockedCount: blockedCount)
        report.isHidden = false
        guard !reduceMotion, let reportLayer = report.layer, let displayLayer = layer else { return }

        let timing = CAMediaTimingFunction(controlPoints: 0.65, 0, 0.35, 1)
        let reveal = CALayer()
        reveal.backgroundColor = NSColor.black.cgColor
        reveal.anchorPoint = .zero
        reveal.frame = bounds
        reportLayer.mask = reveal

        let wiper = makeWiper(height: bounds.height + 20)
        wiper.position = CGPoint(x: bounds.width + wiper.bounds.width, y: bounds.midY)
        displayLayer.addSublayer(wiper)

        CATransaction.begin()
        CATransaction.setCompletionBlock {
            wiper.removeFromSuperlayer()
            reportLayer.mask = nil
        }
        let grow = CABasicAnimation(keyPath: "bounds.size.width")
        grow.fromValue = 0
        grow.duration = Self.wipeDuration
        grow.timingFunction = timing
        reveal.add(grow, forKey: "reveal")
        let drag = CABasicAnimation(keyPath: "position.x")
        drag.fromValue = -wiper.bounds.width / 2
        drag.duration = Self.wipeDuration
        drag.timingFunction = timing
        wiper.add(drag, forKey: "drag")
        CATransaction.commit()
    }
}

// The wiper blade: dark rubber with an orange holder, glowing onto what it has just cleared
private func makeWiper(height: CGFloat) -> CALayer {
    let blade = CAGradientLayer()
    blade.bounds = CGRect(x: 0, y: 0, width: 16, height: height)
    blade.colors = [NSColor(hex: 0x2A2A28), NSColor(hex: 0x4D4D49), Palette.orange, Palette.orange, Palette.orangeDeep].map(\.cgColor)
    blade.locations = [0, 0.45, 0.46, 0.7, 1]
    blade.startPoint = CGPoint(x: 0, y: 0.5)
    blade.endPoint = CGPoint(x: 1, y: 0.5)
    blade.cornerRadius = 4
    blade.shadowColor = Palette.orange.cgColor
    blade.shadowOpacity = 0.35
    blade.shadowRadius = 18
    blade.shadowOffset = CGSize(width: 6, height: 0)
    blade.zPosition = 12
    return blade
}

private func dotPattern() -> NSImage {
    NSImage(size: NSSize(width: 4, height: 4), flipped: false) { _ in
        NSColor.white.withAlphaComponent(0.045).setFill()
        NSBezierPath(ovalIn: NSRect(x: 1.2, y: 1.2, width: 1.6, height: 1.6)).fill()
        return true
    }
}
