# Fortuner Racer — Build & Install Guide

A complete iPhone car racing game: you drive a Toyota Fortuner on a highway with
on-screen pedals, a working 6-speed manual gearbox, a steering wheel, headlights,
a rear-view mirror, traffic, obstacles and a full menu/HUD/pause/game-over flow.

This guide takes you from the zip file to the game running on your own iPhone,
signed with your own free Apple ID.

---

## What you need

- A **Mac** with **Xcode 15 or newer** (free from the Mac App Store).
  Xcode 15 requires macOS Ventura 13.5 or later.
- An **iPhone** running **iOS 16 or newer**.
- A **Lightning or USB-C cable** to connect the iPhone to the Mac.
- Your **Apple ID** (a free Apple ID works — no paid Developer Program needed).

> The project is a plain Xcode project with no third-party dependencies, so
> there is nothing to install with CocoaPods, Swift Package Manager or Homebrew.

---

## Step 1 — Unzip the project

1. Download `fortuner-racer-source.zip` and double-click it to unzip.
2. You get a folder called `FortunerRacer` containing:
   - `FortunerRacer.xcodeproj` — the Xcode project
   - `FortunerRacer/` — the Swift source, assets and sounds
   - `BUILD_GUIDE.md` — this file
3. Move the folder somewhere convenient, e.g. `~/Developer/FortunerRacer`.

---

## Step 2 — Open it in Xcode

1. Double-click **`FortunerRacer.xcodeproj`**.
   (Or open Xcode → **File → Open…** → select the `.xcodeproj`.)
2. Xcode opens the project. In the left sidebar you should see the
   `FortunerRacer` group with `Models`, `Scenes`, `Views`, `Audio` and
   `Assets.xcassets`.
3. At the top of the window, next to the Run ▶ button, the scheme should read
   **FortunerRacer**. If it does not, click the scheme name and pick
   **FortunerRacer**.

If Xcode shows a banner about "trusting" the project or asks to enable
"Developer Mode" later, follow the prompts.

---

## Step 3 — Set the Bundle Identifier

The bundle ID must be unique to you. The project ships with a placeholder.

1. In the left sidebar, click the blue **FortunerRacer** project icon at the
   very top.
2. In the main pane, select the **FortunerRacer** target under **TARGETS**.
3. Open the **General** tab.
4. Find **Identity → Bundle Identifier** and change it to something unique,
   for example:

   ```
   com.yourname.fortunerracer
   ```

   Use only letters, numbers, hyphens and dots. If you use a free Apple ID,
   the bundle ID must be unique across all Apple IDs — adding a few digits
   (e.g. `com.ahsan.fortunerracer2026`) avoids collisions.

5. Leave **Version** at `1.0` and **Build** at `1`.

---

## Step 4 — Set the Signing Team

1. Still on the **General** tab, scroll to **Signing & Capabilities**.
2. Tick **Automatically manage signing**.
3. In the **Team** dropdown, choose your Apple ID.
   - If your Apple ID is not listed: click **Add an Account…**, sign in with
     your Apple ID, then come back and select it.
   - A free Apple ID shows as **"Your Name (Personal Team)"**.
4. Xcode will now create a provisioning profile. Wait a few seconds.
   - If you see a red error like *"Failed to register bundle identifier"*,
     the bundle ID is already taken — go back to Step 3 and make it more
     unique.
   - If you see *"No profiles for 'com.…' were found"*, make sure the Team is
     selected and the bundle ID matches.

> **Free Apple ID limits:** apps signed with a free Apple ID expire after
> **7 days**. To keep playing, reconnect the iPhone and press Run ▶ again.
> You can install at most 3 apps at a time with a free account.

---

## Step 5 — Connect your iPhone

1. Plug the iPhone into the Mac with the cable.
2. Unlock the iPhone and tap **Trust** if asked.
3. In Xcode, open the device menu at the top of the window (next to the
   scheme name) and select **your iPhone**.
   - If the iPhone does not appear, open **Window → Devices and Simulators**
     and check it is listed and "Ready".
4. On the iPhone, go to **Settings → Privacy & Security → Developer Mode**,
   turn it **on**, and restart the iPhone when prompted.
   (Developer Mode only appears after the iPhone has been connected to Xcode
   at least once.)

---

## Step 6 — Run the game

1. Press **⌘R** (or click the **Run ▶** button).
2. Xcode builds the app and installs it on your iPhone. The first build takes
   about 30–60 seconds.
3. The first time you run it, the iPhone will show
   *"Untrusted Developer"*. On the iPhone go to
   **Settings → General → VPN & Device Management → Developer App →
   [your Apple ID] → Trust**.
4. Press **⌘R** again (or tap the app icon on the home screen).

The game opens on the **Fortuner Racer** home screen.

---

## How to play

| Control | What it does |
|---|---|
| **GAS** pedal (right, green) | Hold to accelerate |
| **BRAKE** pedal (red) | Hold to slow down |
| **CLUTCH** pedal (blue) | Hold while changing gear |
| **Gearbox** (1–6, N) | Tap a gear while holding the clutch |
| **Steering wheel** (left) | Drag left/right to steer; it springs back |
| **Pause** (top right) | Pause, resume or quit to menu |

**Driving tips**

- The car starts in **1st gear**. Hold **GAS** to pull away.
- To shift up: hold **CLUTCH**, tap the next gear, release **CLUTCH**.
  Shifting without the clutch shows **CLUTCH!** and the gear will not engage.
- The **RPM bar** turns red near the redline — shift up before it does, or
  the rev limiter cuts power and slowly damages the engine.
- Hitting cones, barriers, cars and trucks adds **damage**. At 100% the run
  ends and you see the **WRECKED** screen with your distance, top speed and
  score.
- **Headlights** and the **rear-view mirror** can be toggled in
  **Settings** on the home screen. Headlights are most visible at
  **Dusk** and **Night** (also in Settings).

---

## Troubleshooting

| Problem | Fix |
|---|---|
| *"Failed to register bundle identifier"* | The bundle ID is taken. Change it in **General → Bundle Identifier** to something more unique. |
| *"No profiles for '…' were found"* | Select your Team in **Signing & Capabilities**, and make sure the bundle ID matches. |
| *"Untrusted Developer"* on the iPhone | **Settings → General → VPN & Device Management → Developer App → Trust**. |
| *"Developer Mode required"* | **Settings → Privacy & Security → Developer Mode → On**, then restart the iPhone. |
| The iPhone does not show in the device menu | Unlock the phone, tap **Trust**, and check **Window → Devices and Simulators**. Try a different cable or USB port. |
| Build fails with a Swift error | Make sure you are on **Xcode 15+** and the deployment target is **iOS 16.0** (Project → target → General → Minimum Deployments). |
| App stops opening after a week | Free Apple ID apps expire after 7 days. Reconnect and press **⌘R** to reinstall. |
| No sound | Check the iPhone is not on silent, and that **Sound effects** is on in the game's Settings. |

---

## Project structure

```
FortunerRacer/
├── FortunerRacer.xcodeproj/          Xcode project
├── FortunerRacer/
│   ├── FortunerRacerApp.swift        App entry point
│   ├── Info.plist                    Portrait-only, status bar hidden
│   ├── Models/
│   │   ├── Vehicle.swift             Gear ratios, RPM and torque curve
│   │   ├── CarPhysics.swift          Drivetrain, steering, damage model
│   │   └── GameState.swift           SwiftUI ↔ SpriteKit bridge + HUD model
│   ├── Scenes/
│   │   ├── CarTextures.swift         Procedural car/obstacle sprites
│   │   └── GameScene.swift           Pseudo-3D highway, traffic, mirror
│   ├── Views/
│   │   ├── RootView.swift            Screen switching
│   │   ├── HomeView.swift            Home screen + settings
│   │   ├── DriveView.swift           HUD, wheel, pedals, gearbox, pause
│   │   └── GameOverView.swift        Wrecked screen + restart
│   ├── Audio/                        shift.wav, crash.wav
│   └── Assets.xcassets/              App icon, accent + launch colours
└── BUILD_GUIDE.md
```

---

## Notes

- The game is **portrait only** and designed for iPhone.
- All graphics are drawn in code (Core Graphics) — there are no external image
  files to manage, and the app icon is included in the asset catalog.
- The project has **no network access, no analytics and no third-party SDKs**.
- The code was written and structurally checked, but it has **not been compiled
  in this environment** (there is no Xcode or Swift toolchain here). If Xcode
  reports a small compiler diagnostic on first build, it will be a one-line fix
  — the troubleshooting table covers the common signing and install issues.
