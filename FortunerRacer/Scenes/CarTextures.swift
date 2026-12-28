import SpriteKit
import UIKit

/// All sprites are drawn procedurally with Core Graphics so the project has
/// no binary image dependencies and stays easy to tweak.
enum CarTextures {

    // MARK: Helpers

    private static func make(size: CGSize, _ draw: (CGContext) -> Void) -> SKTexture {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        format.opaque = false
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        let image = renderer.image { ctx in
            draw(ctx.cgContext)
        }
        return SKTexture(image: image)
    }

    private static func fill(_ rect: CGRect, radius: CGFloat, color: UIColor, in ctx: CGContext) {
        let path = UIBezierPath(roundedRect: rect, cornerRadius: radius)
        ctx.setFillColor(color.cgColor)
        ctx.addPath(path.cgPath)
        ctx.fillPath()
    }

    private static func fillEllipse(_ rect: CGRect, color: UIColor, in ctx: CGContext) {
        ctx.setFillColor(color.cgColor)
        ctx.fillEllipse(in: rect)
    }

    // MARK: Player — Toyota Fortuner (rear view)

    static let fortunerRear: SKTexture = make(size: CGSize(width: 300, height: 250)) { ctx in
        // Ground shadow
        fillEllipse(CGRect(x: 14, y: 214, width: 272, height: 30),
                    color: UIColor(white: 0, alpha: 0.35), in: ctx)

        // Roof rails
        fill(CGRect(x: 44, y: 30, width: 70, height: 12), radius: 5,
             color: UIColor(white: 0.22, alpha: 1), in: ctx)
        fill(CGRect(x: 186, y: 30, width: 70, height: 12), radius: 5,
             color: UIColor(white: 0.22, alpha: 1), in: ctx)

        // Body
        fill(CGRect(x: 18, y: 44, width: 264, height: 172), radius: 26,
             color: UIColor(red: 0.93, green: 0.94, blue: 0.95, alpha: 1), in: ctx)

        // Rear window
        fill(CGRect(x: 58, y: 58, width: 184, height: 62), radius: 14,
             color: UIColor(red: 0.10, green: 0.13, blue: 0.17, alpha: 1), in: ctx)
        // Window reflection
        fill(CGRect(x: 70, y: 64, width: 60, height: 14), radius: 7,
             color: UIColor(white: 1, alpha: 0.10), in: ctx)

        // Tail lights
        fill(CGRect(x: 26, y: 122, width: 42, height: 58), radius: 10,
             color: UIColor(red: 0.85, green: 0.10, blue: 0.12, alpha: 1), in: ctx)
        fill(CGRect(x: 232, y: 122, width: 42, height: 58), radius: 10,
             color: UIColor(red: 0.85, green: 0.10, blue: 0.12, alpha: 1), in: ctx)
        // Light inner glow
        fill(CGRect(x: 32, y: 130, width: 30, height: 20), radius: 6,
             color: UIColor(red: 1.0, green: 0.45, blue: 0.40, alpha: 0.85), in: ctx)
        fill(CGRect(x: 238, y: 130, width: 30, height: 20), radius: 6,
             color: UIColor(red: 1.0, green: 0.45, blue: 0.40, alpha: 0.85), in: ctx)

        // Tailgate trim
        fill(CGRect(x: 96, y: 128, width: 108, height: 10), radius: 5,
             color: UIColor(white: 0.55, alpha: 1), in: ctx)

        // Bumper
        fill(CGRect(x: 18, y: 178, width: 264, height: 40), radius: 12,
             color: UIColor(white: 0.20, alpha: 1), in: ctx)
        // Bumper reflectors
        fill(CGRect(x: 40, y: 190, width: 34, height: 10), radius: 4,
             color: UIColor(red: 0.75, green: 0.12, blue: 0.12, alpha: 1), in: ctx)
        fill(CGRect(x: 226, y: 190, width: 34, height: 10), radius: 4,
             color: UIColor(red: 0.75, green: 0.12, blue: 0.12, alpha: 1), in: ctx)

        // Number plate
        fill(CGRect(x: 118, y: 186, width: 64, height: 26), radius: 4,
             color: UIColor(white: 0.96, alpha: 1), in: ctx)
        fill(CGRect(x: 124, y: 194, width: 52, height: 4), radius: 2,
             color: UIColor(white: 0.25, alpha: 1), in: ctx)
        fill(CGRect(x: 124, y: 202, width: 34, height: 4), radius: 2,
             color: UIColor(white: 0.25, alpha: 1), in: ctx)

        // Exhaust
        fill(CGRect(x: 60, y: 214, width: 26, height: 10), radius: 5,
             color: UIColor(white: 0.35, alpha: 1), in: ctx)
    }

    // MARK: Traffic

    static func trafficCar(color: UIColor) -> SKTexture {
        make(size: CGSize(width: 200, height: 170)) { ctx in
            fillEllipse(CGRect(x: 10, y: 146, width: 180, height: 20),
                        color: UIColor(white: 0, alpha: 0.30), in: ctx)
            fill(CGRect(x: 14, y: 30, width: 172, height: 122), radius: 20,
                 color: color, in: ctx)
            fill(CGRect(x: 44, y: 42, width: 112, height: 44), radius: 10,
                 color: UIColor(red: 0.10, green: 0.13, blue: 0.17, alpha: 1), in: ctx)
            fill(CGRect(x: 20, y: 92, width: 30, height: 40), radius: 8,
                 color: UIColor(red: 0.80, green: 0.10, blue: 0.12, alpha: 1), in: ctx)
            fill(CGRect(x: 150, y: 92, width: 30, height: 40), radius: 8,
                 color: UIColor(red: 0.80, green: 0.10, blue: 0.12, alpha: 1), in: ctx)
            fill(CGRect(x: 14, y: 128, width: 172, height: 26), radius: 8,
                 color: UIColor(white: 0.18, alpha: 1), in: ctx)
            fill(CGRect(x: 78, y: 132, width: 44, height: 18), radius: 3,
                 color: UIColor(white: 0.95, alpha: 1), in: ctx)
        }
    }

    static let truck: SKTexture = make(size: CGSize(width: 240, height: 230)) { ctx in
        fillEllipse(CGRect(x: 10, y: 200, width: 220, height: 24),
                    color: UIColor(white: 0, alpha: 0.30), in: ctx)
        fill(CGRect(x: 12, y: 20, width: 216, height: 190), radius: 10,
             color: UIColor(red: 0.86, green: 0.87, blue: 0.88, alpha: 1), in: ctx)
        fill(CGRect(x: 12, y: 20, width: 216, height: 26), radius: 8,
             color: UIColor(red: 0.20, green: 0.22, blue: 0.26, alpha: 1), in: ctx)
        fill(CGRect(x: 24, y: 60, width: 192, height: 8), radius: 4,
             color: UIColor(white: 0.70, alpha: 1), in: ctx)
        fill(CGRect(x: 24, y: 120, width: 192, height: 8), radius: 4,
             color: UIColor(white: 0.70, alpha: 1), in: ctx)
        fill(CGRect(x: 20, y: 176, width: 40, height: 30), radius: 6,
             color: UIColor(red: 0.80, green: 0.10, blue: 0.12, alpha: 1), in: ctx)
        fill(CGRect(x: 180, y: 176, width: 40, height: 30), radius: 6,
             color: UIColor(red: 0.80, green: 0.10, blue: 0.12, alpha: 1), in: ctx)
        fill(CGRect(x: 12, y: 196, width: 216, height: 22), radius: 6,
             color: UIColor(white: 0.16, alpha: 1), in: ctx)
    }

    // MARK: Obstacles

    static let cone: SKTexture = make(size: CGSize(width: 80, height: 110)) { ctx in
        fillEllipse(CGRect(x: 6, y: 92, width: 68, height: 16),
                    color: UIColor(white: 0, alpha: 0.30), in: ctx)
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 40, y: 8))
        path.addLine(to: CGPoint(x: 66, y: 96))
        path.addLine(to: CGPoint(x: 14, y: 96))
        path.closeSubpath()
        ctx.setFillColor(UIColor(red: 0.95, green: 0.42, blue: 0.08, alpha: 1).cgColor)
        ctx.addPath(path)
        ctx.fillPath()
        // White band
        ctx.setFillColor(UIColor(white: 0.97, alpha: 1).cgColor)
        ctx.fill(CGRect(x: 26, y: 52, width: 28, height: 14))
        // Base
        fill(CGRect(x: 8, y: 92, width: 64, height: 14), radius: 4,
             color: UIColor(red: 0.90, green: 0.38, blue: 0.06, alpha: 1), in: ctx)
    }

    static let barrier: SKTexture = make(size: CGSize(width: 220, height: 90)) { ctx in
        fillEllipse(CGRect(x: 6, y: 74, width: 208, height: 14),
                    color: UIColor(white: 0, alpha: 0.30), in: ctx)
        fill(CGRect(x: 4, y: 10, width: 212, height: 66), radius: 6,
             color: UIColor(red: 0.95, green: 0.78, blue: 0.10, alpha: 1), in: ctx)
        // Diagonal stripes
        ctx.saveGState()
        ctx.clip(to: CGRect(x: 4, y: 10, width: 212, height: 66))
        ctx.setFillColor(UIColor(white: 0.10, alpha: 1).cgColor)
        var x: CGFloat = -60
        while x < 240 {
            let p = CGMutablePath()
            p.move(to: CGPoint(x: x, y: 10))
            p.addLine(to: CGPoint(x: x + 26, y: 10))
            p.addLine(to: CGPoint(x: x + 26 + 40, y: 76))
            p.addLine(to: CGPoint(x: x + 40, y: 76))
            p.closeSubpath()
            ctx.addPath(p)
            ctx.fillPath()
            x += 56
        }
        ctx.restoreGState()
    }

    // MARK: Scenery

    static let tree: SKTexture = make(size: CGSize(width: 120, height: 200)) { ctx in
        fill(CGRect(x: 52, y: 120, width: 16, height: 70), radius: 4,
             color: UIColor(red: 0.30, green: 0.22, blue: 0.14, alpha: 1), in: ctx)
        let p = CGMutablePath()
        p.move(to: CGPoint(x: 60, y: 6))
        p.addLine(to: CGPoint(x: 108, y: 130))
        p.addLine(to: CGPoint(x: 12, y: 130))
        p.closeSubpath()
        ctx.setFillColor(UIColor(red: 0.13, green: 0.36, blue: 0.18, alpha: 1).cgColor)
        ctx.addPath(p)
        ctx.fillPath()
    }
}
