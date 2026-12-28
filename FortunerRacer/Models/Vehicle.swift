import Foundation

/// Manual gearbox + engine model for the Fortuner.
/// All values are tuned for an arcade feel rather than real-world accuracy.
enum Gearbox {
    /// 6-speed manual ratios (1st .. 6th).
    static let ratios: [Double] = [3.60, 2.10, 1.40, 1.00, 0.80, 0.66]
    static let finalDrive: Double = 3.90
    static let wheelRadius: Double = 0.36
    static let idleRPM: Double = 800
    static let maxRPM: Double = 6200
    static let redlineRPM: Double = 5600
    static let maxGear: Int = 6
    static let maxSpeedKmh: Double = 220

    /// Engine speed for a given road speed and gear.
    static func rpm(speedMS: Double, gear: Int) -> Double {
        guard gear >= 1, gear <= ratios.count else { return idleRPM }
        let ratio = ratios[gear - 1] * finalDrive
        let wheelRPS = speedMS / (2 * Double.pi * wheelRadius)
        let engineRPS = wheelRPS * ratio
        return max(idleRPM, min(maxRPM, engineRPS * 60))
    }

    /// Torque curve in Nm — peaks around 3200 rpm.
    static func torque(rpm: Double) -> Double {
        let x = (rpm - 3200) / 2400
        let curve = max(0.25, 1.0 - 0.55 * x * x)
        return 420 * curve
    }

    /// Fraction of the rev range, 0...1 — used for the RPM bar.
    static func rpmFraction(_ rpm: Double) -> Double {
        let f = (rpm - idleRPM) / (maxRPM - idleRPM)
        return max(0, min(1, f))
    }
}
