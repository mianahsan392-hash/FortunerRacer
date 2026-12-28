import SwiftUI
import SpriteKit

/// Holds the live SKScene so SwiftUI buttons can call into it.
final class SceneHolder: ObservableObject {
    weak var scene: GameScene?
}

struct DriveView: View {
    @EnvironmentObject private var state: GameState
    @StateObject private var holder = SceneHolder()
    @State private var scene: GameScene = {
        let s = GameScene(size: CGSize(width: 390, height: 844))
        s.scaleMode = .resizeFill
        return s
    }()

    init() {}

    var body: some View {
        ZStack {
            SpriteView(scene: scene, options: [.ignoresSiblingOrder])
                .ignoresSafeArea()
                .onAppear {
                    scene.state = state
                    holder.scene = scene
                    scene.resetRace()
                }

            // HUD — observes only the fast-changing HUDModel.
            VStack(spacing: 0) {
                TopHUDContent(hud: state.hud)
                    .padding(.horizontal, 14)
                    .padding(.top, 8)

                Spacer()

                BottomControls(holder: holder)
                    .padding(.horizontal, 10)
                    .padding(.bottom, 6)
            }

            if state.phase == .paused {
                PauseContent(hud: state.hud)
            }
        }
    }
}

// MARK: - Top HUD

struct TopHUDContent: View {
    @EnvironmentObject private var state: GameState
    @ObservedObject var hud: HUDModel

    init(hud: HUDModel) {
        self.hud = hud
    }

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            // Speed + gear
            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(Int(hud.speedKmh))")
                        .font(.system(size: 44, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .monospacedDigit()
                    Text("km/h")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.55))
                }

                // RPM bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.white.opacity(0.15))
                        Capsule()
                            .fill(hud.isOverRevving
                                  ? Color.red
                                  : LinearGradient(colors: [Color(red: 0.2, green: 0.85, blue: 0.45),
                                                            Color(red: 1.0, green: 0.75, blue: 0.15)],
                                                   startPoint: .leading, endPoint: .trailing))
                            .frame(width: max(4, geo.size.width * CGFloat(hud.rpmFraction)))
                    }
                }
                .frame(width: 120, height: 6)

                HStack(spacing: 6) {
                    Text("GEAR")
                        .font(.system(size: 9, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white.opacity(0.45))
                        .kerning(1.5)
                    Text(hud.gear == 0 ? "N" : "\(hud.gear)")
                        .font(.system(size: 20, weight: .black, design: .rounded))
                        .foregroundStyle(hud.shiftFlash ? Color(red: 1, green: 0.6, blue: 0.15) : .white)
                        .scaleEffect(hud.shiftFlash ? 1.25 : 1.0)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))

            Spacer()

            // Distance + damage
            VStack(alignment: .trailing, spacing: 6) {
                HStack(spacing: 5) {
                    Image(systemName: "road.lanes")
                        .font(.system(size: 11, weight: .bold))
                    Text(String(format: "%.0f m", hud.distanceM))
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                        .monospacedDigit()
                }
                .foregroundStyle(.white)

                // Damage bar
                HStack(spacing: 5) {
                    Image(systemName: "wrench.and.screwdriver.fill")
                        .font(.system(size: 10, weight: .bold))
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.white.opacity(0.15))
                            Capsule()
                                .fill(hud.damage > 70 ? Color.red : Color(red: 1.0, green: 0.55, blue: 0.15))
                                .frame(width: max(2, geo.size.width * CGFloat(hud.damage) / 100))
                        }
                    }
                    .frame(width: 56, height: 5)
                }
                .foregroundStyle(.white.opacity(0.7))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))

            // Pause
            Button {
                state.pause()
            } label: {
                Image(systemName: "pause.fill")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(.ultraThinMaterial, in: Circle())
            }
        }
        .overlay(alignment: .top) {
            if hud.eventFlash > 0.01 {
                Text(hud.lastEvent)
                    .font(.system(size: 15, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(Color.red.opacity(0.75), in: Capsule())
                    .offset(y: 96)
                    .opacity(min(1, hud.eventFlash * 2))
            }
        }
    }
}

// MARK: - Bottom controls

struct BottomControls: View {
    @EnvironmentObject private var state: GameState
    let holder: SceneHolder

    init(holder: SceneHolder) {
        self.holder = holder
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            // Steering wheel
            SteeringWheel()
                .frame(width: 150, height: 150)

            Spacer(minLength: 0)

            // Gearbox
            GearboxContent(hud: state.hud, holder: holder)
                .frame(width: 62)

            Spacer(minLength: 0)

            // Pedals
            HStack(alignment: .bottom, spacing: 8) {
                PedalView(title: "BRAKE", color: Color(red: 0.85, green: 0.18, blue: 0.18),
                          binding: Binding(get: { state.input.brake },
                                           set: { state.input.brake = $0 }))
                    .frame(width: 58, height: 96)

                PedalView(title: "CLUTCH", color: Color(red: 0.30, green: 0.45, blue: 0.85),
                          binding: Binding(get: { state.input.clutch },
                                           set: { state.input.clutch = $0 }))
                    .frame(width: 58, height: 96)

                PedalView(title: "GAS", color: Color(red: 0.20, green: 0.72, blue: 0.35),
                          binding: Binding(get: { state.input.throttle },
                                           set: { state.input.throttle = $0 }))
                    .frame(width: 66, height: 120)
            }
        }
    }
}

// MARK: - Steering wheel

struct SteeringWheel: View {
    @EnvironmentObject private var state: GameState
    @State private var angle: Double = 0

    init() {}

    var body: some View {
        ZStack {
            // Rim
            Circle()
                .strokeBorder(
                    LinearGradient(colors: [Color(white: 0.30), Color(white: 0.12)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 16
                )
                .background(Circle().fill(Color.black.opacity(0.35)))

            // Spokes
            Group {
                Capsule().fill(Color(white: 0.22)).frame(width: 12, height: 62).offset(y: 26)
                Capsule().fill(Color(white: 0.22)).frame(width: 62, height: 12).offset(x: -26)
                Capsule().fill(Color(white: 0.22)).frame(width: 62, height: 12).offset(x: 26)
            }

            // Hub
            Circle()
                .fill(LinearGradient(colors: [Color(white: 0.28), Color(white: 0.10)],
                                     startPoint: .top, endPoint: .bottom))
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: "car.fill")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Color(red: 0.95, green: 0.42, blue: 0.10))
                )

            // Top marker
            Capsule()
                .fill(Color(red: 0.95, green: 0.42, blue: 0.10))
                .frame(width: 6, height: 18)
                .offset(y: -62)
        }
        .rotationEffect(.degrees(angle))
        .contentShape(Circle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    let dx = value.translation.width
                    let target = max(-1, min(1, Double(dx) / 70.0))
                    state.input.steer = target
                    angle = target * 110
                }
                .onEnded { _ in
                    state.input.steer = 0
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                        angle = 0
                    }
                }
        )
    }
}

// MARK: - Pedal

struct PedalView: View {
    let title: String
    let color: Color
    @Binding var binding: Double
    @State private var pressed = false

    init(title: String, color: Color, binding: Binding<Double>) {
        self.title = title
        self.color = color
        self._binding = binding
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.black.opacity(0.45))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.18), lineWidth: 1)
                    )

                // Fill level
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(color.opacity(0.85))
                    .frame(height: max(0, geo.size.height * CGFloat(binding)))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                Text(title)
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .kerning(1)
                    .padding(.bottom, 10)
            }
        }
        .scaleEffect(pressed ? 0.96 : 1.0)
        .animation(.easeOut(duration: 0.1), value: pressed)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    pressed = true
                    binding = 1.0
                }
                .onEnded { _ in
                    pressed = false
                    binding = 0.0
                }
        )
    }
}

// MARK: - Gearbox

struct GearboxContent: View {
    @EnvironmentObject private var state: GameState
    @ObservedObject var hud: HUDModel
    let holder: SceneHolder

    init(hud: HUDModel, holder: SceneHolder) {
        self.hud = hud
        self.holder = holder
    }

    var body: some View {
        VStack(spacing: 4) {
            Text("GEAR")
                .font(.system(size: 8, weight: .heavy, design: .rounded))
                .foregroundStyle(.white.opacity(0.5))
                .kerning(1.5)

            ForEach((0...6).reversed(), id: \.self) { g in
                Button {
                    holder.scene?.selectGear(g)
                } label: {
                    Text(g == 0 ? "N" : "\(g)")
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                        .foregroundStyle(hud.gear == g ? .black : .white.opacity(0.85))
                        .frame(width: 44, height: 30)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(hud.gear == g
                                      ? Color(red: 1.0, green: 0.55, blue: 0.15)
                                      : Color.white.opacity(0.10))
                        )
                }
                .buttonStyle(.plain)
            }

            if hud.grindFlash {
                Text("CLUTCH!")
                    .font(.system(size: 8, weight: .black, design: .rounded))
                    .foregroundStyle(.red)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 6)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

// MARK: - Pause overlay

struct PauseContent: View {
    @EnvironmentObject private var state: GameState
    @ObservedObject var hud: HUDModel

    init(hud: HUDModel) {
        self.hud = hud
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.65).ignoresSafeArea()

            VStack(spacing: 18) {
                Text("PAUSED")
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .kerning(3)

                VStack(spacing: 6) {
                    statRow("Distance", String(format: "%.0f m", hud.distanceM))
                    statRow("Speed", "\(Int(hud.speedKmh)) km/h")
                    statRow("Gear", hud.gear == 0 ? "N" : "\(hud.gear)")
                    statRow("Damage", "\(Int(hud.damage))%")
                }
                .padding(.horizontal, 26)
                .padding(.vertical, 16)
                .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                Button {
                    state.resume()
                } label: {
                    Text("RESUME")
                        .font(.system(size: 17, weight: .heavy, design: .rounded))
                        .kerning(2)
                        .foregroundStyle(.black)
                        .frame(width: 220, height: 52)
                        .background(Color(red: 1.0, green: 0.55, blue: 0.15),
                                    in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }

                Button {
                    state.goHome()
                } label: {
                    Text("QUIT TO MENU")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .kerning(1.5)
                        .foregroundStyle(.white.opacity(0.8))
                        .frame(width: 220, height: 46)
                        .background(Color.white.opacity(0.10),
                                    in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }
        }
    }

    private func statRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.55))
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
        }
        .frame(width: 190)
    }
}
