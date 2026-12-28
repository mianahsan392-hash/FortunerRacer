import Foundation
import SwiftUI
import Combine

enum GamePhase: Equatable {
    case home
    case playing
    case paused
    case gameOver
}

enum TimeOfDay: String, CaseIterable, Identifiable {
    case day = "Day"
    case dusk = "Dusk"
    case night = "Night"

    var id: String { rawValue }
}

/// Fast-changing values pushed from the scene every frame.
/// Kept separate from `GameState` so only the HUD re-renders at 60 fps —
/// the driving screen and the SpriteView are not rebuilt each frame.
final class HUDModel: ObservableObject {
    @Published var speedKmh: Double = 0
    @Published var gear: Int = 1
    @Published var rpmFraction: Double = 0
    @Published var isOverRevving: Bool = false
    @Published var distanceM: Double = 0
    @Published var damage: Double = 0
    @Published var score: Int = 0
    @Published var shiftFlash: Bool = false
    @Published var grindFlash: Bool = false
    @Published var limiterActive: Bool = false
    @Published var lastEvent: String = ""
    @Published var eventFlash: Double = 0

    func reset() {
        speedKmh = 0
        gear = 1
        rpmFraction = 0
        isOverRevving = false
        distanceM = 0
        damage = 0
        score = 0
        shiftFlash = false
        grindFlash = false
        limiterActive = false
        lastEvent = ""
        eventFlash = 0
    }
}

/// Observable bridge between the SpriteKit scene and the SwiftUI screens.
final class GameState: ObservableObject {

    @Published var phase: GamePhase = .home
    @Published var bestDistanceM: Double = 0
    @Published var isNewBest: Bool = false
    @Published var timeOfDay: TimeOfDay = .day
    @Published var headlightsOn: Bool = true
    @Published var showMirror: Bool = true
    @Published var showGrid: Bool = true
    @Published var soundOn: Bool = true

    let hud = HUDModel()
    let input = ControlInput()

    private let bestKey = "fortuner.bestDistance"

    init() {
        bestDistanceM = UserDefaults.standard.double(forKey: bestKey)
    }

    func startRace() {
        input.reset()
        hud.reset()
        isNewBest = false
        phase = .playing
    }

    func pause() {
        guard phase == .playing else { return }
        input.reset()
        phase = .paused
    }

    func resume() {
        guard phase == .paused else { return }
        phase = .playing
    }

    func endRace() {
        guard phase == .playing else { return }
        phase = .gameOver
        if hud.distanceM > bestDistanceM {
            bestDistanceM = hud.distanceM
            isNewBest = true
            UserDefaults.standard.set(hud.distanceM, forKey: bestKey)
        }
    }

    func goHome() {
        input.reset()
        phase = .home
    }

    func flashEvent(_ text: String) {
        hud.lastEvent = text
        hud.eventFlash = 1.0
    }
}
