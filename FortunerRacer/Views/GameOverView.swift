import SwiftUI

struct GameOverView: View {
    @EnvironmentObject private var state: GameState

    init() {}

    var body: some View {
        GameOverContent(hud: state.hud)
    }
}

struct GameOverContent: View {
    @EnvironmentObject private var state: GameState
    @ObservedObject var hud: HUDModel

    init(hud: HUDModel) {
        self.hud = hud
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.10, green: 0.03, blue: 0.03),
                                    Color(red: 0.03, green: 0.03, blue: 0.05)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 22) {
                Spacer()

                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 54, weight: .bold))
                    .foregroundStyle(Color(red: 1.0, green: 0.45, blue: 0.15))

                Text("WRECKED")
                    .font(.system(size: 40, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .kerning(4)

                if state.isNewBest {
                    Text("NEW BEST DISTANCE")
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .foregroundStyle(.black)
                        .kerning(2)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(Color(red: 1.0, green: 0.75, blue: 0.15), in: Capsule())
                }

                VStack(spacing: 12) {
                    resultRow("DISTANCE", String(format: "%.0f m", hud.distanceM))
                    resultRow("TOP SPEED", "\(Int(hud.speedKmh)) km/h")
                    resultRow("SCORE", "\(hud.score)")
                    resultRow("BEST", String(format: "%.0f m", state.bestDistanceM))
                }
                .padding(.horizontal, 28)
                .padding(.vertical, 20)
                .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .padding(.horizontal, 30)

                Spacer()

                Button {
                    state.startRace()
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "arrow.clockwise")
                        Text("RESTART")
                            .font(.system(size: 18, weight: .heavy, design: .rounded))
                            .kerning(2)
                    }
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 17)
                    .background(
                        LinearGradient(colors: [Color(red: 1.0, green: 0.55, blue: 0.15),
                                                Color(red: 0.92, green: 0.32, blue: 0.05)],
                                       startPoint: .top, endPoint: .bottom),
                        in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                    )
                }
                .padding(.horizontal, 34)

                Button {
                    state.goHome()
                } label: {
                    Text("MAIN MENU")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .kerning(1.5)
                        .foregroundStyle(.white.opacity(0.8))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .padding(.horizontal, 34)
                .padding(.bottom, 30)
            }
        }
    }

    private func resultRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.5))
                .kerning(1.5)
            Spacer()
            Text(value)
                .font(.system(size: 18, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
        }
    }
}
