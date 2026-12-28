# Fortuner Racer

An iPhone car racing game built with **SwiftUI + SpriteKit**. You drive a Toyota
Fortuner on a highway with a full manual gearbox, on-screen pedals, a steering
wheel, headlights, a rear-view mirror, traffic and obstacles.

## Features

- **Home screen** with best-distance record and a Settings sheet
  (time of day, headlights, mirror, lane grid, sound).
- **Driving screen** with:
  - GAS, BRAKE and CLUTCH pedals
  - 6-speed manual gearbox (N, 1–6) — shifting requires the clutch
  - Steering wheel that turns the car and springs back
  - HUD: speed, RPM bar, gear, distance, damage, pause
- **Highway** with lane markings, solid edge lines, trees, traffic cars,
  trucks, cones and barriers.
- **Headlights** (visible at dusk/night) and a **rear-view mirror** showing
  traffic behind you.
- **Pause** overlay with stats, **game over** screen with restart, and a
  persistent best distance.
- **Procedural graphics** — every sprite is drawn in code, so there are no
  external image assets.

## Requirements

- Xcode 15 or newer
- iOS 16.0 or newer
- An Apple ID (free is fine) for signing

## Getting started

See **`BUILD_GUIDE.md`** for the step-by-step instructions: open the project,
set the bundle ID and signing team, connect your iPhone and press ⌘R.

## Project layout

| Path | Purpose |
|---|---|
| `FortunerRacer/FortunerRacerApp.swift` | App entry point |
| `FortunerRacer/Models/Vehicle.swift` | Gear ratios, RPM, torque curve |
| `FortunerRacer/Models/CarPhysics.swift` | Drivetrain, steering, damage |
| `FortunerRacer/Models/GameState.swift` | SwiftUI ↔ SpriteKit bridge |
| `FortunerRacer/Scenes/CarTextures.swift` | Procedural sprites |
| `FortunerRacer/Scenes/GameScene.swift` | Highway, traffic, mirror |
| `FortunerRacer/Views/` | Home, driving, game-over screens |
| `FortunerRacer/Audio/` | Shift and crash sound effects |
