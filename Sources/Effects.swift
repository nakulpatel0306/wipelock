import Cocoa

// MARK: - Effects (soap bubbles for keys, comic bursts for clicks and scrolls, the squeegee)

enum CaughtInput {
    case key(String)
    case click
    case scroll
}

// The covers are up on every display at once, so these stay small: a capped number of
// layers, each removed as soon as its animation ends
private let maxBubbles = 24
private let maxBursts = 8

private let clickWords = ["SPLISH!", "SCRUB!", "BLORP!", "SPLOSH!", "POP!"]
private let scrollWords = ["SQUEAK!", "SWOOSH!"]
private let burstColors = [Palette.yellow, Palette.pink, Palette.aqua]

private let keyNames: [Int64: String] = [
    36: "⏎", 48: "⇥", 49: "space", 51: "⌫", 53: "esc", 117: "⌦", 76: "⏎",
    123: "←", 124: "→", 125: "↓", 126: "↑",
    122: "F1", 120: "F2", 99: "F3", 118: "F4", 96: "F5", 97: "F6",
    98: "F7", 100: "F8", 101: "F9", 109: "F10", 103: "F11", 111: "F12",
]

// What a key's bubble says: its letter, or a short name for keys that don't type one
func keyLabel(for event: CGEvent) -> String {
    let code = event.getIntegerValueField(.keyboardEventKeycode)
    if let name = keyNames[code] { return name }
    var length = 0
    var characters = [UniChar](repeating: 0, count: 4)
    event.keyboardGetUnicodeString(maxStringLength: 4, actualStringLength: &length, unicodeString: &characters)
    let typed = String(utf16CodeUnits: characters, count: length).trimmingCharacters(in: .whitespacesAndNewlines.union(.controlCharacters))
    return typed.isEmpty ? "•" : typed.uppercased()
}

private func random(_ range: ClosedRange<CGFloat>) -> CGFloat { CGFloat.random(in: range) }

// A soap film: clear in the middle, a rainbow rim and a bright highlight. Drawn once and shared.
let bubbleImage: CGImage = {
    // Drawn in a 160pt box at 2x, so it stays sharp on Retina screens at the biggest bubble size
    let context = CGContext(data: nil, width: 320, height: 320, bitsPerComponent: 8, bytesPerRow: 0,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.scaleBy(x: 2, y: 2)
    let centre = CGPoint(x: 80, y: 80)
    let film = CGGradient(colorsSpace: nil, colors: [
        Palette.violet.withAlphaComponent(0.06).cgColor,
        Palette.aqua.withAlphaComponent(0.16).cgColor,
        NSColor.white.withAlphaComponent(0.28).cgColor,
    ] as CFArray, locations: [0.55, 0.8, 1])!
    context.drawRadialGradient(film, startCenter: centre, startRadius: 0, endCenter: centre, endRadius: 79, options: [])

    // CGContext has no conic gradient before macOS 14, so the rim is drawn as many short arcs
    let rim: [NSColor] = [Palette.aqua, Palette.violet, Palette.pink, Palette.yellow, Palette.aqua]
    let steps = 120
    context.setLineWidth(5)
    for step in 0..<steps {
        let t = CGFloat(step) / CGFloat(steps)
        let segment = min(Int(t * 4), 3)
        let blend = t * 4 - CGFloat(segment)
        let colour = rim[segment].blended(withFraction: blend, of: rim[segment + 1]) ?? rim[segment]
        context.setStrokeColor(colour.withAlphaComponent(0.85).cgColor)
        let start = CGFloat.pi * 2 * t + 2.2
        context.addArc(center: centre, radius: 77, startAngle: start, endAngle: start + CGFloat.pi * 2 / CGFloat(steps) + 0.01, clockwise: false)
        context.strokePath()
    }

    let shine = CGGradient(colorsSpace: nil, colors: [
        NSColor.white.withAlphaComponent(0.95).cgColor, NSColor.white.withAlphaComponent(0).cgColor,
    ] as CFArray, locations: [0.3, 1])!
    let spot = CGPoint(x: 52, y: 115)
    context.drawRadialGradient(shine, startCenter: spot, startRadius: 0, endCenter: spot, endRadius: 22, options: [])
    return context.makeImage()!
}()

// A comic star with uneven points, centred on the origin
private func starPath(radius: CGFloat) -> CGPath {
    let path = CGMutablePath()
    let points = 24
    for index in 0..<points {
        let angle = CGFloat(index) / CGFloat(points) * .pi * 2
        let reach = index % 2 == 1 ? 44 : [72, 64, 70, 60][(index / 2) % 4]
        let point = CGPoint(x: cos(angle) * CGFloat(reach) * radius / 72, y: sin(angle) * CGFloat(reach) * radius / 72)
        index == 0 ? path.move(to: point) : path.addLine(to: point)
    }
    path.closeSubpath()
    return path
}

final class EffectsView: NSView {
    private var bubbles: [CALayer] = []
    private var bursts: [CALayer] = []

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        translatesAutoresizingMaskIntoConstraints = false
    }

    required init?(coder: NSCoder) { fatalError() }

    private func track(_ layer: CALayer, in list: inout [CALayer], max: Int) {
        if list.count >= max { list.removeFirst().removeFromSuperlayer() }
        list.append(layer)
        self.layer?.addSublayer(layer)
    }

    private func forget(_ layer: CALayer) {
        layer.removeFromSuperlayer()
        bubbles.removeAll { $0 === layer }
        bursts.removeAll { $0 === layer }
    }

    // Floats up from the bottom of the screen with a gentle wobble, then pops
    func bubble(_ label: String = "") {
        guard !reduceMotion, bounds.width > 0 else { return }
        let size = random(64...92)
        // Rise in lanes either side of the text, so the unlock instructions never sit under a bubble
        let lane = Bool.random() ? random(0.05...0.3) : random(0.7...0.95)
        let start = CGPoint(x: lane * bounds.width, y: random(0.08...0.18) * bounds.height)
        let end = CGPoint(x: start.x + random(-40...40), y: start.y + random(0.42...0.62) * bounds.height)
        let life = Double(random(2.4...3.2))

        let bubble = CALayer()
        bubble.bounds = CGRect(x: 0, y: 0, width: size, height: size)
        bubble.position = end
        bubble.opacity = 0

        let skin = CALayer()
        skin.frame = bubble.bounds
        skin.contents = bubbleImage
        bubble.addSublayer(skin)
        if !label.isEmpty {
            let small = label.count > 1 && label.rangeOfCharacter(from: .letters) != nil
            let text = CAShapeLayer()
            text.path = textPath(label, font: displayFont(size * (small ? 0.22 : 0.36), .semibold))
            text.fillColor = Palette.text.cgColor
            text.shadowColor = Palette.deep.cgColor
            text.shadowOpacity = 0.6
            text.shadowRadius = 3
            text.shadowOffset = .zero
            text.position = CGPoint(x: size / 2, y: size / 2)
            skin.addSublayer(text)
        }

        let wobble = CABasicAnimation(keyPath: "transform")
        wobble.fromValue = NSValue(caTransform3D: CATransform3DRotate(CATransform3DMakeScale(1.05, 0.95, 1), 0.07, 0, 0, 1))
        wobble.toValue = NSValue(caTransform3D: CATransform3DRotate(CATransform3DMakeScale(0.95, 1.05, 1), -0.07, 0, 0, 1))
        wobble.duration = 1.3
        wobble.autoreverses = true
        wobble.repeatCount = .infinity
        wobble.timeOffset = Double(random(0...1.3))
        wobble.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        skin.add(wobble, forKey: "wobble")

        let rise = CAKeyframeAnimation(keyPath: "position")
        rise.values = [start, CGPoint(x: start.x, y: start.y + 10), end, end].map { NSValue(point: $0) }
        rise.keyTimes = [0, 0.1, 0.88, 1]
        rise.timingFunctions = [CAMediaTimingFunction(name: .easeOut), CAMediaTimingFunction(controlPoints: 0.2, 0.6, 0.4, 1),
                                CAMediaTimingFunction(name: .linear)]
        let grow = CAKeyframeAnimation(keyPath: "transform.scale")
        grow.values = [0.2, 1, 1, 1.28, 1.5]
        grow.keyTimes = [0, 0.1, 0.88, 0.94, 1]
        let fade = CAKeyframeAnimation(keyPath: "opacity")
        fade.values = [0, 1, 1, 0.6, 0]
        fade.keyTimes = grow.keyTimes
        let journey = CAAnimationGroup()
        journey.animations = [rise, grow, fade]
        journey.duration = life

        CATransaction.begin()
        CATransaction.setCompletionBlock { [weak self] in self?.forget(bubble) }
        bubble.add(journey, forKey: "journey")
        CATransaction.commit()
        track(bubble, in: &bubbles, max: maxBubbles)
    }

    // A sound effect on a star, off to one side of the headline. The pointer is hidden and
    // frozen while the lock is on, so it lands at random rather than under it.
    func burst(scroll: Bool) {
        guard !reduceMotion, bounds.width > 0 else { return }
        let side: CGFloat = Bool.random() ? 1 : -1
        let point = CGPoint(x: bounds.midX + side * random(0.3...0.4) * bounds.width,
                            y: bounds.midY + random(-0.28...0.3) * bounds.height)

        let burst = CALayer()
        burst.position = point
        burst.opacity = 0
        let tilted = CALayer()
        tilted.setAffineTransform(CGAffineTransform(rotationAngle: random(-0.21...0.21)))
        burst.addSublayer(tilted)

        let star = CAShapeLayer()
        star.path = starPath(radius: 84)
        star.fillColor = burstColors.randomElement()!.cgColor
        star.strokeColor = Palette.deep.cgColor
        star.lineWidth = 3
        star.lineJoin = .round
        let word = textPath((scroll ? scrollWords : clickWords).randomElement()!, font: displayFont(36, .bold))
        // Outline under the fill, like a comic's lettering
        let outline = CAShapeLayer()
        outline.path = word
        outline.fillColor = Palette.deep.cgColor
        outline.strokeColor = Palette.deep.cgColor
        outline.lineWidth = 8
        outline.lineJoin = .round
        let fill = CAShapeLayer()
        fill.path = word
        fill.fillColor = Palette.text.cgColor
        [star, outline, fill].forEach(tilted.addSublayer)

        let pop = CAKeyframeAnimation(keyPath: "transform")
        pop.values = [
            CATransform3DMakeScale(0.2, 0.2, 1), CATransform3DMakeScale(1.12, 1.12, 1), CATransform3DIdentity,
            CATransform3DIdentity, CATransform3DScale(CATransform3DMakeTranslation(0, 16, 0), 0.6, 0.6, 1),
        ].map { NSValue(caTransform3D: $0) }
        pop.keyTimes = [0, 0.16, 0.25, 0.75, 1]
        let fade = CAKeyframeAnimation(keyPath: "opacity")
        fade.values = [0, 1, 1, 0]
        fade.keyTimes = [0, 0.2, 0.75, 1]
        let group = CAAnimationGroup()
        group.animations = [pop, fade]
        group.duration = 0.95

        CATransaction.begin()
        CATransaction.setCompletionBlock { [weak self] in self?.forget(burst) }
        burst.add(group, forKey: "burst")
        CATransaction.commit()
        track(burst, in: &bursts, max: maxBursts)
    }
}

// The squeegee that drags the lock screen away on unlock. Taller than the screen, so its
// ends never show, with the blade on the right edge of the layer.
func makeSqueegee(height: CGFloat) -> CALayer {
    let tall = height * 1.12
    let squeegee = CALayer()
    squeegee.bounds = CGRect(x: 0, y: 0, width: 288, height: tall)
    squeegee.anchorPoint = CGPoint(x: 1, y: 0.5)

    // A wet shine trails behind the rubber blade
    let trail = CAGradientLayer()
    trail.colors = [NSColor.white.withAlphaComponent(0).cgColor, NSColor.white.withAlphaComponent(0.1).cgColor]
    trail.startPoint = CGPoint(x: 0, y: 0.5)
    trail.endPoint = CGPoint(x: 1, y: 0.5)
    trail.frame = CGRect(x: 0, y: 0, width: 260, height: tall)

    let blade = CAGradientLayer()
    blade.colors = [Palette.line, NSColor(hex: 0x6B5CFF), Palette.aqua].map(\.cgColor)
    blade.startPoint = CGPoint(x: 0, y: 0.5)
    blade.endPoint = CGPoint(x: 1, y: 0.5)
    blade.frame = CGRect(x: 260, y: 0, width: 28, height: tall)
    blade.cornerRadius = 12
    blade.borderWidth = 3
    blade.borderColor = Palette.deep.cgColor
    blade.shadowColor = Palette.aqua.cgColor
    blade.shadowOpacity = 0.5
    blade.shadowRadius = 22
    blade.shadowOffset = CGSize(width: 16, height: 0)

    let handle = CALayer()
    handle.frame = CGRect(x: 282, y: tall / 2 - 13, width: 50, height: 26)
    handle.backgroundColor = Palette.pink.cgColor
    handle.borderWidth = 3
    handle.borderColor = Palette.deep.cgColor
    handle.cornerRadius = 13
    handle.maskedCorners = [.layerMaxXMinYCorner, .layerMaxXMaxYCorner]

    [trail, blade, handle].forEach(squeegee.addSublayer)
    return squeegee
}
