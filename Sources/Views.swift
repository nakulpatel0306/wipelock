import Cocoa

// MARK: - Shine

// The meter fills over two minutes of washing (or the whole timer, if that's shorter),
// and every blocked input counts as two more seconds of scrubbing
func shineLevel(elapsed: Int, blocked: Int) -> CGFloat {
    min(1, CGFloat(elapsed + 2 * blocked) / CGFloat(min(totalSeconds, 120)))
}

func shineName(_ level: CGFloat) -> String {
    switch level {
    case ..<0.2: return "Grubby"
    case ..<0.4: return "Sudsy"
    case ..<0.6: return "Scrubbed"
    case ..<0.8: return "Gleaming"
    case ..<1: return "Sparkling"
    default: return "Squeaky"
    }
}

// MARK: - Pieces

private func withoutAnimation(_ changes: () -> Void) {
    CATransaction.begin()
    CATransaction.setDisableActions(true)
    changes()
    CATransaction.commit()
}

private func caps(_ text: String, size: CGFloat = 13, color: NSColor = Palette.muted) -> NSTextField {
    makeLabel(text.uppercased(), font: bodyFont(size, .semibold), color: color, tracking: size * 0.08)
}

// Deep ink with a pink glow top left, aqua top right and violet rising from below
final class Backdrop: NSView {
    private let base = CAGradientLayer()
    // Centre and radii as fractions of the view, measured from the top left like the website's CSS
    private let glows: [(layer: CAGradientLayer, centre: CGPoint, radii: CGSize)] = [
        (CAGradientLayer(), CGPoint(x: 0.12, y: 0.08), CGSize(width: 0.55, height: 0.5)),
        (CAGradientLayer(), CGPoint(x: 0.92, y: 0.16), CGSize(width: 0.5, height: 0.5)),
        (CAGradientLayer(), CGPoint(x: 0.5, y: 0.78), CGSize(width: 0.75, height: 0.5)),
    ]

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        translatesAutoresizingMaskIntoConstraints = false
        base.colors = [Palette.backgroundTop.cgColor, Palette.background.cgColor]
        base.startPoint = CGPoint(x: 0.5, y: 1)
        base.endPoint = CGPoint(x: 0.5, y: 0)
        layer?.addSublayer(base)
        for (glow, colour) in zip(glows.map(\.layer), [Palette.pink.withAlphaComponent(0.22),
                                                        Palette.aqua.withAlphaComponent(0.16),
                                                        NSColor(hex: 0x7E5CFF, alpha: 0.3)]) {
            glow.type = .radial
            glow.colors = [colour.cgColor, colour.withAlphaComponent(0).cgColor]
            glow.locations = [0, 0.7]
            glow.startPoint = CGPoint(x: 0.5, y: 0.5)
            glow.endPoint = CGPoint(x: 1, y: 1)
            layer?.addSublayer(glow)
        }
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        withoutAnimation {
            base.frame = bounds
            for glow in glows {
                let size = CGSize(width: 2 * glow.radii.width * bounds.width, height: 2 * glow.radii.height * bounds.height)
                glow.layer.frame = CGRect(x: glow.centre.x * bounds.width - size.width / 2,
                                          y: (1 - glow.centre.y) * bounds.height - size.height / 2,
                                          width: size.width, height: size.height)
            }
        }
    }
}

// A chunky key with an edge it presses down into
final class Keycap: NSView {
    private let face = CALayer()
    private let glyph = CAShapeLayer()

    var isLit = false { didSet { applyStyle() } }

    init(_ symbol: String) {
        super.init(frame: .zero)
        wantsLayer = true
        translatesAutoresizingMaskIntoConstraints = false
        widthAnchor.constraint(equalToConstant: 48).isActive = true
        heightAnchor.constraint(equalToConstant: 48).isActive = true
        face.cornerRadius = 12
        face.borderWidth = 2
        face.shadowOpacity = 1
        face.shadowRadius = 0
        glyph.path = textPath(symbol, font: displayFont(20, .semibold))
        face.addSublayer(glyph)
        layer?.addSublayer(face)
        withoutAnimation(applyStyle)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        withoutAnimation {
            face.bounds = bounds
            glyph.position = CGPoint(x: bounds.midX, y: bounds.midY)
            face.position = CGPoint(x: bounds.midX, y: bounds.midY - (isLit ? 3 : 0))
        }
    }

    private func applyStyle() {
        CATransaction.begin()
        CATransaction.setAnimationDuration(reduceMotion ? 0 : 0.12)
        face.backgroundColor = (isLit ? Palette.aqua : Palette.keycap).cgColor
        face.borderColor = (isLit ? Palette.aqua : Palette.keycapBorder).cgColor
        face.shadowColor = (isLit ? Palette.aquaEdge : Palette.deep).cgColor
        face.shadowOffset = CGSize(width: 0, height: isLit ? -2 : -5)
        face.position = CGPoint(x: bounds.midX, y: bounds.midY - (isLit ? 3 : 0))
        glyph.fillColor = (isLit ? Palette.background : Palette.text).cgColor
        CATransaction.commit()
    }
}

// A label over a big number, for the countdown and the blocked count
final class Gauge: NSStackView {
    private let value: NSTextField

    init(_ title: String, color: NSColor = Palette.text, trailing: Bool = false) {
        value = makeLabel("", font: displayFont(30, .semibold), color: color)
        super.init(frame: .zero)
        orientation = .vertical
        alignment = trailing ? .trailing : .leading
        spacing = 6
        translatesAutoresizingMaskIntoConstraints = false
        [caps(title), value].forEach(addArrangedSubview)
    }

    required init?(coder: NSCoder) { fatalError() }

    func show(_ text: String) { value.stringValue = text }
}

// "Shine level" and a bar that fills from aqua through pink to yellow
final class ShineMeter: NSStackView {
    private let title = caps("Shine level")
    private let track = NSView()
    private let colours = CAGradientLayer()
    // The gradient stays put and this dark cover slides off it, so the colours never squash
    private let cover = CALayer()

    var level: CGFloat = 0 {
        didSet {
            title.attributedStringValue = NSAttributedString(string: "SHINE LEVEL  ", attributes: [
                .font: bodyFont(13, .semibold), .foregroundColor: Palette.muted, .kern: 1.04,
            ]) + NSAttributedString(string: shineName(level).uppercased(), attributes: [
                .font: bodyFont(13, .bold), .foregroundColor: Palette.yellow, .kern: 1.04,
            ])
            needsLayout = true
        }
    }

    override init(frame: NSRect) {
        super.init(frame: frame)
        orientation = .vertical
        alignment = .centerX
        spacing = 8
        translatesAutoresizingMaskIntoConstraints = false

        track.wantsLayer = true
        track.layer?.cornerRadius = 7
        track.layer?.borderWidth = 2
        track.layer?.borderColor = Palette.line.cgColor
        track.layer?.masksToBounds = true
        colours.colors = [Palette.aqua, Palette.violet, Palette.pink, Palette.yellow].map(\.cgColor)
        colours.locations = [0, 0.5, 0.75, 1]
        colours.startPoint = CGPoint(x: 0, y: 0.5)
        colours.endPoint = CGPoint(x: 1, y: 0.5)
        cover.backgroundColor = Palette.deep.cgColor
        cover.anchorPoint = .zero
        track.layer?.addSublayer(colours)
        track.layer?.addSublayer(cover)
        track.translatesAutoresizingMaskIntoConstraints = false
        track.widthAnchor.constraint(equalToConstant: 340).isActive = true
        track.heightAnchor.constraint(equalToConstant: 14).isActive = true
        [title, track].forEach(addArrangedSubview)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        withoutAnimation {
            colours.frame = track.bounds
            cover.bounds = track.bounds
        }
        // A springy little overshoot each time it creeps up
        CATransaction.begin()
        CATransaction.setAnimationDuration(reduceMotion ? 0 : 0.6)
        CATransaction.setAnimationTimingFunction(CAMediaTimingFunction(controlPoints: 0.34, 1.56, 0.64, 1))
        cover.position = CGPoint(x: track.bounds.width * level, y: 0)
        CATransaction.commit()
    }
}

private func + (lhs: NSAttributedString, rhs: NSAttributedString) -> NSAttributedString {
    let joined = NSMutableAttributedString(attributedString: lhs)
    joined.append(rhs)
    return joined
}

// The pink "Car wash in progress" pill, with a dot that pulses like a recording light
final class Kicker: NSView {
    private let dot = CALayer()

    init(_ text: String) {
        super.init(frame: .zero)
        wantsLayer = true
        translatesAutoresizingMaskIntoConstraints = false
        layer?.cornerRadius = 15
        layer?.borderWidth = 1.5
        layer?.borderColor = Palette.pink.withAlphaComponent(0.45).cgColor
        layer?.backgroundColor = Palette.pink.withAlphaComponent(0.12).cgColor

        let label = makeLabel(text.uppercased(), font: displayFont(13, .semibold), color: NSColor(hex: 0xFFC2E0), tracking: 1.56)
        addSubview(label)
        dot.backgroundColor = Palette.pink.cgColor
        dot.cornerRadius = 4
        dot.shadowColor = Palette.pink.cgColor
        dot.shadowOpacity = 1
        dot.shadowRadius = 5
        dot.shadowOffset = .zero
        dot.frame = CGRect(x: 13, y: 11, width: 8, height: 8)
        layer?.addSublayer(dot)
        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 30),
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 29),
            label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            label.centerYAnchor.constraint(equalTo: centerYAnchor),
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func startPulsing() {
        guard !reduceMotion else { return }
        let pulse = CABasicAnimation(keyPath: "opacity")
        pulse.toValue = 0.35
        pulse.duration = 0.7
        pulse.autoreverses = true
        pulse.repeatCount = .infinity
        pulse.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        dot.add(pulse, forKey: "pulse")
    }
}

final class Sparkle: NSView {
    init(size: CGFloat, color: NSColor) {
        super.init(frame: NSRect(x: 0, y: 0, width: size, height: size))
        wantsLayer = true
        translatesAutoresizingMaskIntoConstraints = false
        widthAnchor.constraint(equalToConstant: size).isActive = true
        heightAnchor.constraint(equalToConstant: size).isActive = true
        let star = CAShapeLayer()
        var scale = CGAffineTransform(scaleX: size / 24, y: size / 24)
        star.path = svgPath("M12 0C13 8 16 11 24 12C16 13 13 16 12 24C11 16 8 13 0 12C8 11 11 8 12 0Z").copy(using: &scale)
        star.fillColor = color.cgColor
        layer?.addSublayer(star)
    }

    required init?(coder: NSCoder) { fatalError() }
}

final class StatTile: NSView {
    private let value: NSTextField

    init(_ title: String, color: NSColor) {
        value = makeLabel("", font: displayFont(30, .semibold), color: color)
        super.init(frame: .zero)
        wantsLayer = true
        translatesAutoresizingMaskIntoConstraints = false
        layer?.cornerRadius = 18
        layer?.borderWidth = 2
        layer?.borderColor = Palette.line.cgColor
        layer?.backgroundColor = Palette.surface.withAlphaComponent(0.7).cgColor
        let stack = NSStackView(views: [caps(title), value])
        stack.orientation = .vertical
        stack.spacing = 4
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            widthAnchor.constraint(greaterThanOrEqualToConstant: 150),
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 14),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -14),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 20),
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func show(_ text: String) { value.stringValue = text }
}

// MARK: - Finish card, revealed by the squeegee on unlock

final class FinishView: NSView {
    private let duck = DuckView(size: 210)
    private let time = StatTile("Scrub time", color: Palette.text)
    private let pokes = StatTile("Pokes blocked", color: Palette.pink)
    private let shine = StatTile("Shine level", color: Palette.yellow)
    private let note = makeLabel("", font: bodyFont(19, .medium), color: Palette.aqua)

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        translatesAutoresizingMaskIntoConstraints = false

        let title = makeLabel("Squeaky clean", font: displayFont(92, .bold), color: Palette.text)
        title.shadow = inkShadow()
        let bigSparkle = Sparkle(size: 40, color: Palette.yellow)
        let smallSparkle = Sparkle(size: 26, color: Palette.aqua)
        let stats = NSStackView(views: [time, pokes, shine])
        stats.spacing = 14
        stats.distribution = .fillEqually
        let stack = NSStackView(views: [duck, title, stats, note])
        stack.orientation = .vertical
        stack.alignment = .centerX
        stack.setCustomSpacing(10, after: duck)
        stack.setCustomSpacing(32, after: title)
        stack.setCustomSpacing(22, after: stats)
        stack.translatesAutoresizingMaskIntoConstraints = false

        [Backdrop(), stack, bigSparkle, smallSparkle].forEach(addSubview)
        let backdrop = subviews[0]
        NSLayoutConstraint.activate([
            backdrop.leadingAnchor.constraint(equalTo: leadingAnchor),
            backdrop.trailingAnchor.constraint(equalTo: trailingAnchor),
            backdrop.topAnchor.constraint(equalTo: topAnchor),
            backdrop.bottomAnchor.constraint(equalTo: bottomAnchor),
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -10),
            bigSparkle.trailingAnchor.constraint(equalTo: title.leadingAnchor, constant: -8),
            bigSparkle.topAnchor.constraint(equalTo: title.topAnchor, constant: -6),
            smallSparkle.leadingAnchor.constraint(equalTo: title.trailingAnchor, constant: 8),
            smallSparkle.bottomAnchor.constraint(equalTo: title.bottomAnchor, constant: -10),
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func show(timedOut: Bool, seconds: Int, blocked: Int) {
        let level = shineLevel(elapsed: seconds, blocked: blocked)
        time.show(formatTime(seconds))
        pokes.show("\(blocked)")
        shine.show(shineName(level))
        note.stringValue = timedOut ? "Time's up, so the wash ended on its own." : "Keyboard and trackpad are free again."
    }

    func celebrate() { duck.popIn() }
}

private func inkShadow() -> NSShadow {
    let shadow = NSShadow()
    shadow.shadowColor = Palette.deep
    shadow.shadowOffset = NSSize(width: 0, height: -4)
    shadow.shadowBlurRadius = 0
    return shadow
}

// MARK: - The cover

final class CoverView: NSView {
    // How long the finish card stays up before the cover fades: the squeegee, then a moment to read it
    static let finishHold: TimeInterval = reduceMotion ? 1.6 : 2.2
    private static let wipeDuration: CFTimeInterval = 0.85

    private let effects = EffectsView()
    private let duck = DuckView(size: 240)
    private let kicker = Kicker("Car wash in progress")
    private let command = Keycap("⌘")
    private let shift = Keycap("⇧")
    private let letter = Keycap("U")
    private let countdown = Gauge("Unlocks on its own in")
    private let blocked = Gauge("Pokes blocked", color: Palette.pink, trailing: true)
    private let meter = ShineMeter()
    private let finish = FinishView()
    // Above everything, so the squeegee passes over the finish card it reveals
    private let wipe = NSView()

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.backgroundColor = Palette.background.cgColor

        let title = makeLabel("Scrub-a-dub-dub", font: displayFont(96, .bold), color: Palette.text)
        title.shadow = inkShadow()
        let subtitle = makeLabel("Your keyboard and trackpad are locked. Scrub away.",
                                 font: bodyFont(21), color: Palette.body)
        let press = makeLabel("Press", font: displayFont(18, .medium), color: Palette.body)
        let toUnlock = makeLabel("to unlock", font: displayFont(18, .medium), color: Palette.body)
        let hint = NSStackView(views: [press, command, shift, letter, toUnlock])
        hint.spacing = 10
        hint.setCustomSpacing(14, after: press)
        hint.setCustomSpacing(14, after: letter)

        let stack = NSStackView(views: [duck, kicker, title, subtitle, hint])
        stack.orientation = .vertical
        stack.alignment = .centerX
        stack.setCustomSpacing(6, after: duck)
        stack.setCustomSpacing(16, after: kicker)
        stack.setCustomSpacing(10, after: title)
        stack.setCustomSpacing(36, after: subtitle)
        stack.translatesAutoresizingMaskIntoConstraints = false

        finish.isHidden = true
        wipe.wantsLayer = true
        wipe.translatesAutoresizingMaskIntoConstraints = false

        let backdrop = Backdrop()
        [backdrop, effects, stack, countdown, meter, blocked, finish, wipe].forEach(addSubview)
        for fill in [backdrop, effects, finish, wipe] {
            NSLayoutConstraint.activate([
                fill.leadingAnchor.constraint(equalTo: leadingAnchor),
                fill.trailingAnchor.constraint(equalTo: trailingAnchor),
                fill.topAnchor.constraint(equalTo: topAnchor),
                fill.bottomAnchor.constraint(equalTo: bottomAnchor),
            ])
        }
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -40),

            countdown.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 48),
            countdown.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -44),
            blocked.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -48),
            blocked.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -44),
            meter.centerXAnchor.constraint(equalTo: centerXAnchor),
            meter.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -48),
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func update(secondsLeft: Int, blockedCount: Int) {
        countdown.show(formatTime(secondsLeft))
        blocked.show("\(blockedCount)")
        meter.level = shineLevel(elapsed: totalSeconds - secondsLeft, blocked: blockedCount)
    }

    func showModifiers(_ flags: CGEventFlags) {
        command.isLit = flags.contains(.maskCommand)
        shift.isLit = flags.contains(.maskShift)
    }

    // The duck springs in and a handful of suds float up as the lock goes on
    func startWash() {
        duck.popIn()
        duck.startIdling()
        kicker.startPulsing()
        for index in 0..<6 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.14 * Double(index)) { self.effects.bubble() }
        }
    }

    func react(to input: CaughtInput) {
        duck.hop()
        switch input {
        case .key(let label): effects.bubble(label)
        case .click: effects.burst(scroll: false)
        case .scroll: effects.burst(scroll: true)
        }
    }

    // The squeegee drags the lock screen off to the right, leaving the finish card behind it
    func showFinish(timedOut: Bool, seconds: Int, blockedCount: Int) {
        letter.isLit = true
        finish.show(timedOut: timedOut, seconds: seconds, blocked: blockedCount)
        finish.isHidden = false
        guard !reduceMotion, let finishLayer = finish.layer, let wipeLayer = wipe.layer else { return }

        let reach = bounds.width + 60
        let timing = CAMediaTimingFunction(controlPoints: 0.65, 0, 0.35, 1)
        let reveal = CALayer()
        reveal.backgroundColor = NSColor.black.cgColor
        reveal.anchorPoint = .zero
        reveal.frame = CGRect(x: 0, y: 0, width: reach, height: bounds.height)
        finishLayer.mask = reveal

        let squeegee = makeSqueegee(height: bounds.height)
        squeegee.position = CGPoint(x: reach, y: bounds.midY)
        wipeLayer.addSublayer(squeegee)

        CATransaction.begin()
        CATransaction.setCompletionBlock { [finish] in
            squeegee.removeFromSuperlayer()
            finishLayer.mask = nil
            finish.celebrate()
        }
        let grow = CABasicAnimation(keyPath: "bounds.size.width")
        grow.fromValue = 0
        grow.duration = Self.wipeDuration
        grow.timingFunction = timing
        reveal.add(grow, forKey: "reveal")

        let drag = CABasicAnimation(keyPath: "position.x")
        drag.fromValue = 0
        let tilt = CABasicAnimation(keyPath: "transform.rotation.z")
        tilt.fromValue = 3 * CGFloat.pi / 180
        tilt.toValue = -3 * CGFloat.pi / 180
        let move = CAAnimationGroup()
        move.animations = [drag, tilt]
        move.duration = Self.wipeDuration
        move.timingFunction = timing
        squeegee.add(move, forKey: "drag")
        CATransaction.commit()
    }
}

final class CoverWindow: NSWindow {
    override var canBecomeKey: Bool { true }
}
