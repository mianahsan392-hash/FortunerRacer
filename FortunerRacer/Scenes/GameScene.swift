import SpriteKit
import UIKit

/// Pseudo-3D highway racer. The road is projected with a simple perspective
/// transform: objects live in (lateral metres, distance-along-road metres)
/// and are projected to screen space every frame.
final class GameScene: SKScene {

    // MARK: Wiring
    weak var state: GameState?

    // MARK: Simulation
    private var physics = CarPhysics()
    private var lastTime: TimeInterval = 0
    private var spawnCursor: Double = 0
    private var eventCooldown: Double = 0

    // MARK: Projection constants
    private let nearZ: Double = 8
    private let horizonFraction: CGFloat = 0.40
    private var horizonY: CGFloat = 0
    private var pixelsPerMeter: CGFloat = 26
    private var bottomInset: CGFloat = 34

    // MARK: Nodes
    private let worldNode = SKNode()
    private let skyNode = SKShapeNode()
    private let roadNode = SKShapeNode()
    private let edgeLeft = SKShapeNode()
    private let edgeRight = SKShapeNode()
    private let playerNode = SKSpriteNode()
    private let headlightNode = SKShapeNode()
    private let mirrorNode = SKNode()
    private let mirrorRoad = SKShapeNode()
    private let mirrorCars = SKNode()
    private let vignette = SKShapeNode()

    private var laneDashes: [SKShapeNode] = []
    private var scenery: [SKSpriteNode] = []
    private var traffic: [TrafficUnit] = []

    private struct TrafficUnit {
        let node: SKSpriteNode
        var worldZ: Double
        var x: Double
        var speed: Double
        var kind: Kind
        var hit: Bool = false

        enum Kind { case car, truck, cone, barrier }
    }

    // MARK: Lifecycle

    override func didMove(to view: SKView) {
        backgroundColor = .black
        scaleMode = .resizeFill
        buildScene()
        layout()
    }

    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        layout()
    }

    private func buildScene() {
        addChild(worldNode)

        skyNode.zPosition = -100
        skyNode.strokeColor = .clear
        worldNode.addChild(skyNode)

        roadNode.zPosition = -50
        roadNode.strokeColor = .clear
        worldNode.addChild(roadNode)

        edgeLeft.zPosition = -40
        edgeLeft.strokeColor = .clear
        edgeRight.zPosition = -40
        edgeRight.strokeColor = .clear
        worldNode.addChild(edgeLeft)
        worldNode.addChild(edgeRight)

        for _ in 0..<12 {
            let dash = SKShapeNode()
            dash.strokeColor = .clear
            dash.zPosition = -30
            worldNode.addChild(dash)
            laneDashes.append(dash)
        }

        for _ in 0..<14 {
            let tree = SKSpriteNode(texture: CarTextures.tree)
            tree.anchorPoint = CGPoint(x: 0.5, y: 0)
            tree.zPosition = -20
            worldNode.addChild(tree)
            scenery.append(tree)
        }

        headlightNode.zPosition = -10
        headlightNode.strokeColor = .clear
        headlightNode.fillColor = UIColor(red: 1.0, green: 0.96, blue: 0.80, alpha: 0.16)
        headlightNode.isHidden = true
        worldNode.addChild(headlightNode)

        playerNode.texture = CarTextures.fortunerRear
        playerNode.anchorPoint = CGPoint(x: 0.5, y: 0)
        playerNode.zPosition = 10
        worldNode.addChild(playerNode)

        buildMirror()

        vignette.zPosition = 200
        vignette.strokeColor = .clear
        vignette.fillColor = UIColor(white: 0, alpha: 0.0)
        vignette.isUserInteractionEnabled = false
        addChild(vignette)
    }

    private func buildMirror() {
        mirrorNode.zPosition = 150
        addChild(mirrorNode)

        let bg = SKShapeNode(rectOf: CGSize(width: 132, height: 78), cornerRadius: 10)
        bg.fillColor = UIColor(white: 0.05, alpha: 0.92)
        bg.strokeColor = UIColor(white: 1, alpha: 0.35)
        bg.lineWidth = 1.5
        mirrorNode.addChild(bg)

        mirrorRoad.strokeColor = .clear
        mirrorRoad.fillColor = UIColor(white: 0.22, alpha: 1)
        mirrorNode.addChild(mirrorRoad)

        mirrorCars.zPosition = 2
        mirrorNode.addChild(mirrorCars)

        let label = SKLabelNode(text: "REAR")
        label.fontName = "AvenirNext-Bold"
        label.fontSize = 8
        label.fontColor = UIColor(white: 1, alpha: 0.55)
        label.position = CGPoint(x: 0, y: -30)
        label.zPosition = 5
        mirrorNode.addChild(label)
    }

    // MARK: Layout

    private func layout() {
        guard size.width > 0 else { return }
        horizonY = size.height * horizonFraction
        pixelsPerMeter = size.width / 16.5

        // Sky gradient
        let skyPath = CGMutablePath()
        skyPath.addRect(CGRect(x: 0, y: horizonY, width: size.width, height: size.height - horizonY))
        skyNode.path = skyPath
        skyNode.fillColor = skyColor()

        // Road trapezoid
        let roadPath = CGMutablePath()
        let farZ = 260.0
        roadPath.move(to: point(x: -CarPhysics.roadHalfWidth, z: 0))
        roadPath.addLine(to: point(x: CarPhysics.roadHalfWidth, z: 0))
        roadPath.addLine(to: point(x: CarPhysics.roadHalfWidth, z: farZ))
        roadPath.addLine(to: point(x: -CarPhysics.roadHalfWidth, z: farZ))
        roadPath.closeSubpath()
        roadNode.path = roadPath
        roadNode.fillColor = roadColor()

        // Solid edge lines
        edgeLeft.path = quad(x: -6.7, width: 0.18, z1: 0, z2: farZ)
        edgeRight.path = quad(x: 6.7, width: 0.18, z1: 0, z2: farZ)
        edgeLeft.fillColor = UIColor(white: 0.92, alpha: 0.85)
        edgeRight.fillColor = UIColor(white: 0.92, alpha: 0.85)

        // Mirror position (top-right, under the HUD)
        mirrorNode.position = CGPoint(x: size.width - 82, y: size.height - 150)

        // Vignette
        let vp = CGMutablePath()
        vp.addRect(CGRect(origin: .zero, size: size))
        vignette.path = vp
        vignette.fillColor = UIColor(white: 0, alpha: 0.0)

        playerNode.size = CGSize(width: 300, height: 250)
        playerNode.setScale(0.62)
    }

    private func skyColor() -> UIColor {
        switch state?.timeOfDay ?? .day {
        case .day:  return UIColor(red: 0.42, green: 0.66, blue: 0.90, alpha: 1)
        case .dusk: return UIColor(red: 0.36, green: 0.24, blue: 0.42, alpha: 1)
        case .night: return UIColor(red: 0.04, green: 0.05, blue: 0.10, alpha: 1)
        }
    }

    private func roadColor() -> UIColor {
        switch state?.timeOfDay ?? .day {
        case .day:  return UIColor(red: 0.24, green: 0.25, blue: 0.27, alpha: 1)
        case .dusk: return UIColor(red: 0.20, green: 0.19, blue: 0.22, alpha: 1)
        case .night: return UIColor(red: 0.10, green: 0.10, blue: 0.12, alpha: 1)
        }
    }

    // MARK: Projection

    private func scale(at z: Double) -> CGFloat {
        let s = nearZ / (max(0, z) + nearZ)
        return CGFloat(s)
    }

    private func point(x: Double, z: Double) -> CGPoint {
        let s = scale(at: z)
        let camX = physics.lateral * 0.30
        let px = size.width / 2 + CGFloat(x - camX) * pixelsPerMeter * s
        let py = horizonY + (size.height - horizonY - bottomInset) * s
        return CGPoint(x: px, y: py)
    }

    private func quad(x: Double, width: Double, z1: Double, z2: Double) -> CGPath {
        let p = CGMutablePath()
        p.move(to: point(x: x - width / 2, z: z1))
        p.addLine(to: point(x: x + width / 2, z: z1))
        p.addLine(to: point(x: x + width / 2, z: z2))
        p.addLine(to: point(x: x - width / 2, z: z2))
        p.closeSubpath()
        return p
    }

    // MARK: Frame loop

    override func update(_ currentTime: TimeInterval) {
        guard let state else { return }
        if lastTime == 0 { lastTime = currentTime }
        let dt = min(currentTime - lastTime, 1.0 / 20.0)
        lastTime = currentTime

        guard state.phase == .playing else {
            if state.phase == .home { idleScene() }
            return
        }

        physics.update(dt: dt, input: state.input)
        eventCooldown = max(0, eventCooldown - dt)

        updateTraffic(dt: dt)
        updateScenery()
        updateLaneDashes()
        updatePlayer()
        updateHeadlights()
        updateMirror()
        pushState()

        if physics.damage >= 100 {
            state.endRace()
        }
    }

    private func idleScene() {
        // Gentle idle animation on the home screen.
        physics.speed = 0
        updateLaneDashes()
        updatePlayer()
        updateHeadlights()
        updateMirror()
    }

    // MARK: Traffic

    private func updateTraffic(dt: Double) {
        // Spawn ahead
        let spawnAhead = physics.distance + 220
        while spawnCursor < spawnAhead {
            spawnCursor += Double.random(in: 26...52)
            spawnUnit(at: spawnCursor)
        }

        var i = 0
        while i < traffic.count {
            var unit = traffic[i]

            // Move traffic along the road
            unit.worldZ += unit.speed * dt
            let relZ = unit.worldZ - physics.distance

            if relZ < -14 {
                unit.node.removeFromParent()
                traffic.remove(at: i)
                continue
            }

            // Collision check
            if !unit.hit, abs(relZ) < 3.2, abs(unit.x - physics.lateral) < 1.7 {
                unit.hit = true
                let severity: Double
                switch unit.kind {
                case .cone: severity = 6
                case .barrier: severity = 22
                case .car: severity = 30
                case .truck: severity = 45
                }
                let wrecked = physics.applyImpact(severity: severity)
                if state?.soundOn == true { playCrash() }
                if eventCooldown <= 0 {
                    state?.flashEvent(unit.kind == .cone ? "CONE HIT" : "COLLISION!")
                    eventCooldown = 1.2
                }
                if wrecked { state?.endRace() }
            }

            // Project
            let s = scale(at: relZ)
            unit.node.position = point(x: unit.x, z: relZ)
            unit.node.setScale(max(0.05, s * 0.62))
            unit.node.zPosition = CGFloat(1000 - relZ)
            unit.node.alpha = relZ > 200 ? 0 : 1

            traffic[i] = unit
            i += 1
        }
    }

    private func spawnUnit(at worldZ: Double) {
        let roll = Double.random(in: 0...1)
        let laneX = Double(Int.random(in: -1...1)) * CarPhysics.laneWidth

        if roll < 0.42 {
            // Traffic car
            let colors: [UIColor] = [
                UIColor(red: 0.20, green: 0.32, blue: 0.55, alpha: 1),
                UIColor(red: 0.55, green: 0.16, blue: 0.16, alpha: 1),
                UIColor(red: 0.18, green: 0.18, blue: 0.20, alpha: 1),
                UIColor(red: 0.75, green: 0.75, blue: 0.78, alpha: 1),
                UIColor(red: 0.16, green: 0.42, blue: 0.30, alpha: 1)
            ]
            let node = SKSpriteNode(texture: CarTextures.trafficCar(color: colors.randomElement()!))
            node.anchorPoint = CGPoint(x: 0.5, y: 0)
            node.size = CGSize(width: 200, height: 170)
            worldNode.addChild(node)
            traffic.append(TrafficUnit(node: node, worldZ: worldZ, x: laneX,
                                       speed: Double.random(in: 14...24), kind: .car))
        } else if roll < 0.58 {
            let node = SKSpriteNode(texture: CarTextures.truck)
            node.anchorPoint = CGPoint(x: 0.5, y: 0)
            node.size = CGSize(width: 240, height: 230)
            worldNode.addChild(node)
            traffic.append(TrafficUnit(node: node, worldZ: worldZ, x: laneX,
                                       speed: Double.random(in: 11...17), kind: .truck))
        } else if roll < 0.80 {
            let node = SKSpriteNode(texture: CarTextures.cone)
            node.anchorPoint = CGPoint(x: 0.5, y: 0)
            node.size = CGSize(width: 80, height: 110)
            worldNode.addChild(node)
            traffic.append(TrafficUnit(node: node, worldZ: worldZ,
                                       x: Double.random(in: -5.5...5.5),
                                       speed: 0, kind: .cone))
        } else {
            let node = SKSpriteNode(texture: CarTextures.barrier)
            node.anchorPoint = CGPoint(x: 0.5, y: 0)
            node.size = CGSize(width: 220, height: 90)
            worldNode.addChild(node)
            traffic.append(TrafficUnit(node: node, worldZ: worldZ,
                                       x: Double.random(in: -4.5...4.5),
                                       speed: 0, kind: .barrier))
        }
    }

    // MARK: Scenery

    private func updateScenery() {
        let spacing = 22.0
        let offset = physics.distance.truncatingRemainder(dividingBy: spacing)
        for (index, tree) in scenery.enumerated() {
            let side: Double = index % 2 == 0 ? -1 : 1
            let baseZ = Double(index / 2) * spacing * 2 + spacing
            let z = baseZ - offset
            let s = scale(at: z)
            tree.position = point(x: side * (9.5 + Double(index % 3) * 1.2), z: z)
            tree.setScale(max(0.05, s * 0.9))
            tree.zPosition = CGFloat(-20 - z)
            tree.alpha = z > 200 ? 0 : 1
        }
    }

    private func updateLaneDashes() {
        let period = 9.0
        let dashLength = 3.0
        let offset = physics.distance.truncatingRemainder(dividingBy: period)
        let boundaries: [Double] = [-3.5, 0, 3.5]

        var idx = 0
        for boundary in boundaries {
            for k in 0..<4 {
                guard idx < laneDashes.count else { break }
                let z1 = Double(k) * period - offset
                let z2 = z1 + dashLength
                let dash = laneDashes[idx]
                if z2 < 0.5 {
                    dash.path = nil
                } else {
                    dash.path = quad(x: boundary, width: 0.16, z1: max(0.5, z1), z2: z2)
                    dash.fillColor = UIColor(white: 0.95, alpha: 0.75)
                }
                idx += 1
            }
        }
    }

    // MARK: Player

    private func updatePlayer() {
        let s = scale(at: 0)
        let p = point(x: physics.lateral, z: 0)
        playerNode.position = CGPoint(x: p.x, y: p.y - 6)
        playerNode.setScale(0.62 * s)
        playerNode.zRotation = CGFloat(-physics.heading * 0.9)

        // Brake light glow
        if let state, state.input.brake > 0.1 {
            playerNode.color = UIColor(red: 1, green: 0.2, blue: 0.2, alpha: 1)
            playerNode.colorBlendFactor = 0.18 * CGFloat(state.input.brake)
        } else {
            playerNode.colorBlendFactor = 0
        }
    }

    private func updateHeadlights() {
        guard let state else { return }
        let on = state.headlightsOn && (state.timeOfDay != .day)
        headlightNode.isHidden = !on
        guard on else { return }

        let p = CGMutablePath()
        let left = point(x: physics.lateral - 1.4, z: 0)
        let right = point(x: physics.lateral + 1.4, z: 0)
        let farL = point(x: physics.lateral - 5.0, z: 55)
        let farR = point(x: physics.lateral + 5.0, z: 55)
        p.move(to: left)
        p.addLine(to: right)
        p.addLine(to: farR)
        p.addLine(to: farL)
        p.closeSubpath()
        headlightNode.path = p
        headlightNode.fillColor = UIColor(red: 1.0, green: 0.96, blue: 0.80, alpha: 0.14)
    }

    // MARK: Rear-view mirror

    private func updateMirror() {
        guard let state else { return }
        mirrorNode.isHidden = !state.showMirror
        guard state.showMirror else { return }

        // Mini road trapezoid inside the mirror
        let w: CGFloat = 132, h: CGFloat = 78
        let p = CGMutablePath()
        p.move(to: CGPoint(x: -w * 0.42, y: -h * 0.5))
        p.addLine(to: CGPoint(x: w * 0.42, y: -h * 0.5))
        p.addLine(to: CGPoint(x: w * 0.10, y: h * 0.5))
        p.addLine(to: CGPoint(x: -w * 0.10, y: h * 0.5))
        p.closeSubpath()
        mirrorRoad.path = p

        mirrorCars.removeAllChildren()

        // Cars behind the player, projected into the mirror
        for unit in traffic {
            let relZ = unit.worldZ - physics.distance
            guard relZ < -1, relZ > -90 else { continue }
            let depth = abs(relZ)
            let t = CGFloat(1.0 - min(1.0, depth / 90.0))   // 1 = close, 0 = far
            let y = -h * 0.5 + t * h * 0.85
            let x = CGFloat(unit.x - physics.lateral) * (0.9 + t * 2.2)
            let dot = SKShapeNode(rectOf: CGSize(width: 10 + t * 14, height: 6 + t * 8), cornerRadius: 2)
            dot.fillColor = unit.kind == .cone ? UIColor(red: 0.95, green: 0.45, blue: 0.1, alpha: 1)
                                               : UIColor(red: 0.85, green: 0.2, blue: 0.2, alpha: 1)
            dot.strokeColor = .clear
            dot.position = CGPoint(x: x, y: y)
            dot.alpha = 0.35 + t * 0.65
            mirrorCars.addChild(dot)
        }
    }

    // MARK: State push

    private func pushState() {
        guard let state else { return }
        let hud = state.hud
        hud.speedKmh = physics.speedKmh
        hud.gear = physics.gear
        hud.rpmFraction = physics.rpmFraction
        hud.isOverRevving = physics.isOverRevving
        hud.distanceM = physics.distance
        hud.damage = physics.damage
        hud.shiftFlash = physics.shiftFlash > 0
        hud.grindFlash = physics.grindFlash > 0
        hud.limiterActive = physics.limiterActive
        hud.score = Int(physics.distance) + Int(physics.speedKmh) * 2
        hud.eventFlash = max(0, hud.eventFlash - 0.016)
    }

    // MARK: Commands from SwiftUI

    func resetRace() {
        physics.reset()
        spawnCursor = physics.distance + 60
        for unit in traffic { unit.node.removeFromParent() }
        traffic.removeAll()
        lastTime = 0
        updateLaneDashes()
        updatePlayer()
        updateHeadlights()
        updateMirror()
    }

    func shiftUp() {
        guard let state else { return }
        if physics.shiftUp(clutch: state.input.clutch) {
            if state.soundOn { playShift() }
        }
    }

    func shiftDown() {
        guard let state else { return }
        if physics.shiftDown(clutch: state.input.clutch) {
            if state.soundOn { playShift() }
        }
    }

    func selectGear(_ gear: Int) {
        guard let state else { return }
        if physics.selectGear(gear, clutch: state.input.clutch) {
            if state.soundOn { playShift() }
        }
    }

    // MARK: Sound

    private func playShift() {
        run(SKAction.playSoundFileNamed("shift.wav", waitForCompletion: false))
    }

    private func playCrash() {
        run(SKAction.playSoundFileNamed("crash.wav", waitForCompletion: false))
    }
}
