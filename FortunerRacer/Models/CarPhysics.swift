import Foundation

/// Player inputs, written by the on-screen controls and read by the scene.
final class ControlInput {
    var throttle: Double = 0      // 0...1
    var brake: Double = 0         // 0...1
    var clutch: Double = 0        // 0 = engaged, 1 = fully pressed
    var steer: Double = 0         // -1 (left) ... 1 (right)
    var handbrake: Bool = false

    func reset() {
        throttle = 0
        brake = 0
        clutch = 0
        steer = 0
        handbrake = false
    }
}

/// Pure simulation of the Fortuner's drivetrain and road behaviour.
/// No SpriteKit types here so the model stays testable and cheap to step.
struct CarPhysics {

    // MARK: Tuning
    static let mass: Double = 2100            // kg
    static let dragCoefficient: Double = 0.42
    static let rollingResistance: Double = 0.015
    static let brakeForceMax: Double = 16000  // N
    static let maxLateralSpeed: Double = 9.0  // m/s at full lock
    static let roadHalfWidth: Double = 7.0    // metres from centre to barrier
    static let laneCount: Int = 4
    static let laneWidth: Double = 3.5

    // MARK: State
    var speed: Double = 0          // m/s
    var gear: Int = 1              // 0 = neutral, 1...6
    var rpm: Double = Gearbox.idleRPM
    var lateral: Double = 0        // metres from road centre
    var heading: Double = 0        // radians, visual yaw
    var distance: Double = 0       // metres travelled
    var damage: Double = 0         // 0...100
    var engineOn: Bool = true
    var stalled: Bool = false
    var shiftFlash: Double = 0     // seconds remaining of "gear changed" feedback
    var grindFlash: Double = 0     // seconds remaining of "clutch not pressed" feedback
    var limiterActive: Bool = false

    // MARK: Derived
    var speedKmh: Double { speed * 3.6 }
    var rpmFraction: Double { Gearbox.rpmFraction(rpm) }
    var isOverRevving: Bool { rpm >= Gearbox.redlineRPM }

    // MARK: Gear changes

    /// Returns true when the gear actually changed. Shifting without the clutch
    /// pressed grinds and leaves the gearbox where it was.
    mutating func shiftUp(clutch: Double) -> Bool {
        guard gear < Gearbox.maxGear else { return false }
        guard clutch > 0.55 else {
            grindFlash = 0.35
            return false
        }
        gear += 1
        shiftFlash = 0.25
        return true
    }

    mutating func shiftDown(clutch: Double) -> Bool {
        guard gear > 0 else { return false }
        guard clutch > 0.55 else {
            grindFlash = 0.35
            return false
        }
        gear -= 1
        shiftFlash = 0.25
        return true
    }

    mutating func selectGear(_ target: Int, clutch: Double) -> Bool {
        let clamped = max(0, min(Gearbox.maxGear, target))
        guard clamped != gear else { return false }
        guard clutch > 0.55 else {
            grindFlash = 0.35
            return false
        }
        gear = clamped
        shiftFlash = 0.25
        return true
    }

    // MARK: Step

    mutating func update(dt: Double, input: ControlInput) {
        let step = min(max(dt, 0), 1.0 / 20.0)

        shiftFlash = max(0, shiftFlash - step)
        grindFlash = max(0, grindFlash - step)

        let clutchEngaged = 1.0 - min(1.0, max(0.0, input.clutch))
        let hasDrive = gear > 0 && clutchEngaged > 0.35 && !stalled

        // --- Engine speed -------------------------------------------------
        if hasDrive {
            let target = Gearbox.rpm(speedMS: speed, gear: gear)
            rpm += (target - rpm) * min(1.0, step * 9.0)
        } else {
            // Clutch in or neutral: engine falls back to idle, blipping with throttle.
            let target = Gearbox.idleRPM + input.throttle * 1800
            rpm += (target - rpm) * min(1.0, step * 5.0)
        }
        rpm = max(Gearbox.idleRPM, min(Gearbox.maxRPM, rpm))

        // --- Drive force --------------------------------------------------
        var driveForce = 0.0
        if hasDrive {
            let ratio = Gearbox.ratios[gear - 1] * Gearbox.finalDrive
            let torque = Gearbox.torque(rpm: rpm)
            driveForce = torque * ratio / Gearbox.wheelRadius * input.throttle * clutchEngaged
        }

        // Rev limiter: cut power above the redline and wear the engine.
        limiterActive = rpm >= Gearbox.redlineRPM && hasDrive
        if limiterActive {
            driveForce *= 0.15
            damage = min(100, damage + step * 1.5)
        }

        // --- Resistance ---------------------------------------------------
        let drag = 0.5 * 1.2 * CarPhysics.dragCoefficient * 2.6 * speed * speed
        let rolling = CarPhysics.rollingResistance * CarPhysics.mass * 9.81
        let brakeForce = input.brake * CarPhysics.brakeForceMax
        let handbrakeForce = input.handbrake ? 9000.0 : 0.0

        let netForce = driveForce - drag - rolling - brakeForce - handbrakeForce
        speed += (netForce / CarPhysics.mass) * step
        speed = max(0, min(Gearbox.maxSpeedKmh / 3.6, speed))

        // --- Steering -----------------------------------------------------
        // Steering authority grows with speed but saturates, so the car is
        // controllable at 20 km/h and still stable at 180 km/h.
        let speedFactor = min(1.0, speed / 6.0) * (1.0 - 0.35 * min(1.0, speed / 60.0))
        let lateralSpeed = input.steer * CarPhysics.maxLateralSpeed * speedFactor
        lateral += lateralSpeed * step
        lateral = max(-CarPhysics.roadHalfWidth, min(CarPhysics.roadHalfWidth, lateral))

        let targetHeading = input.steer * 0.22 * speedFactor
        heading += (targetHeading - heading) * min(1.0, step * 8.0)

        // --- Distance -----------------------------------------------------
        distance += speed * step
    }

    /// Called when the car hits something. Returns true if the car is wrecked.
    mutating func applyImpact(severity: Double) -> Bool {
        damage = min(100, damage + severity)
        speed *= max(0.15, 1.0 - severity / 120.0)
        return damage >= 100
    }

    mutating func reset() {
        speed = 0
        gear = 1
        rpm = Gearbox.idleRPM
        lateral = 0
        heading = 0
        distance = 0
        damage = 0
        stalled = false
        shiftFlash = 0
        grindFlash = 0
        limiterActive = false
    }
}
