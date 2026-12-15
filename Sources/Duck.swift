import Cocoa

// MARK: - Duck
//
// The mascot: a rubber duck in a shower cap with a sponge and spray bottle, the same picture
// as the website's (site/duck.webp). It ships inside WipeLock.app; a bare `swiftc` build run
// from the repo reads it straight from Resources/.
let duckImage: CGImage? = {
    let url = Bundle.main.url(forResource: "duck", withExtension: "png") ?? URL(fileURLWithPath: "Resources/duck.png")
    guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
    return CGImageSourceCreateImageAtIndex(source, 0, nil)
}()

// Reads the few SVG path commands the art uses: absolute M, L, Q, C and Z
func svgPath(_ d: String) -> CGPath {
    let path = CGMutablePath()
    let scanner = Scanner(string: d)
    scanner.charactersToBeSkipped = CharacterSet(charactersIn: " ,")
    func point() -> CGPoint { CGPoint(x: scanner.scanDouble() ?? 0, y: scanner.scanDouble() ?? 0) }
    while !scanner.isAtEnd {
        guard let command = scanner.scanCharacter() else { break }
        switch command {
        case "M": path.move(to: point())
        case "L": path.addLine(to: point())
        case "Q": let control = point(); path.addQuadCurve(to: point(), control: control)
        case "C": let c1 = point(), c2 = point(); path.addCurve(to: point(), control1: c1, control2: c2)
        case "Z": path.closeSubpath()
        default: break
        }
    }
    return path
}

final class DuckView: NSView {
    private let bob = CALayer()
    private let hopper = CALayer()
    private let art = CALayer()
    private var lastHop = Date.distantPast

    init(size: CGFloat) {
        super.init(frame: NSRect(x: 0, y: 0, width: size, height: size))
        wantsLayer = true
        translatesAutoresizingMaskIntoConstraints = false
        widthAnchor.constraint(equalToConstant: size).isActive = true
        heightAnchor.constraint(equalToConstant: size).isActive = true

        art.contents = duckImage
        art.contentsGravity = .resizeAspect
        // Hops squash from the duck's bottom, like it's pushing off the suds
        hopper.anchorPoint = CGPoint(x: 0.5, y: 0)
        hopper.addSublayer(art)
        bob.addSublayer(hopper)
        layer?.addSublayer(bob)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidChangeBackingProperties() {
        super.viewDidChangeBackingProperties()
        art.contentsScale = window?.backingScaleFactor ?? 2
    }

    override func layout() {
        super.layout()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        bob.frame = bounds
        hopper.frame = bounds
        art.frame = bounds
        CATransaction.commit()
    }

    // A gentle bob for as long as the cover is up
    func startIdling() {
        guard !reduceMotion else { return }
        let float = CABasicAnimation(keyPath: "transform.translation.y")
        float.toValue = 5
        let tilt = CABasicAnimation(keyPath: "transform.rotation.z")
        tilt.toValue = 1.5 * CGFloat.pi / 180
        let idle = CAAnimationGroup()
        idle.animations = [float, tilt]
        idle.duration = 1.2
        idle.autoreverses = true
        idle.repeatCount = .infinity
        idle.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        bob.add(idle, forKey: "idle")
    }

    // Springs in when the wash starts
    func popIn() {
        guard !reduceMotion else { return }
        let spring = CASpringAnimation(keyPath: "transform.scale")
        spring.fromValue = 0.5
        spring.toValue = 1
        spring.damping = 9
        spring.initialVelocity = 4
        spring.duration = spring.settlingDuration
        hopper.add(spring, forKey: "pop")
    }

    // Flinches at every poke, at most a few times a second
    func hop() {
        guard !reduceMotion, Date().timeIntervalSince(lastHop) > 0.16 else { return }
        lastHop = Date()

        let squash = CAKeyframeAnimation(keyPath: "transform")
        squash.values = [
            CATransform3DIdentity,
            CATransform3DScale(CATransform3DMakeTranslation(0, -4, 0), 1.06, 0.92, 1),
            CATransform3DScale(CATransform3DMakeTranslation(0, 16, 0), 0.96, 1.05, 1),
            CATransform3DIdentity,
        ].map { NSValue(caTransform3D: $0) }
        squash.keyTimes = [0, 0.18, 0.5, 1]
        squash.duration = 0.42
        squash.timingFunction = CAMediaTimingFunction(name: .easeOut)
        hopper.add(squash, forKey: "hop")
    }
}
