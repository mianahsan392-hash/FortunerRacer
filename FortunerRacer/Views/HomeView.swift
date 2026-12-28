import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var state: GameState
    @State private var showSettings = false

    init() {}

    var body: some View {
        ZStack {
            // Backdrop
            LinearGradient(
                colors: [Color(red: 0.05, green: 0.07, blue: 0.12),
                         Color(red: 0.10, green: 0.13, blue: 0.20),
                         Color(red: 0.03, green: 0.04, blue: 0.07)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            // Road stripe motif
            GeometryReader { geo in
                Path { p in
                    p.move(to: CGPoint(x: geo.size.width * 0.5, y: geo.size.height * 0.30))
                    p.addLine(to: CGPoint(x: geo.size.width * 0.5, y: geo.size.height))
                }
                .stroke(Color.white.opacity(0.05), style: StrokeStyle(lineWidth: 2, dash: [18, 22]))
            }
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer(minLength: 40)

                // Title block
                VStack(spacing: 6) {
                    Text("FORTUNER")
                        .font(.system(size: 46, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(colors: [.white, Color(white: 0.72)],
                                           startPoint: .top, endPoint: .bottom)
                        )
                        .kerning(4)
                    Text("HIGHWAY RACER")
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                        .foregroundStyle(Color(red: 0.95, green: 0.42, blue: 0.10))
                        .kerning(7)
                }
                .padding(.bottom, 26)

                // Car hero
                Image(systemName: "car.side.fill")
                    .font(.system(size: 96, weight: .regular))
                    .foregroundStyle(
                        LinearGradient(colors: [Color(white: 0.95), Color(white: 0.55)],
                                       startPoint: .top, endPoint: .bottom)
                    )
                    .shadow(color: Color(red: 0.95, green: 0.42, blue: 0.10).opacity(0.35), radius: 24)
                    .padding(.bottom, 8)

                Text("Toyota Fortuner · 6-Speed Manual")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.45))
                    .padding(.bottom, 30)

                // Best distance
                HStack(spacing: 8) {
                    Image(systemName: "flag.checkered")
                        .foregroundStyle(Color(red: 0.95, green: 0.42, blue: 0.10))
                    Text("BEST")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.5))
                        .kerning(2)
                    Text(String(format: "%.0f m", state.bestDistanceM))
                        .font(.system(size: 16, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(Color.white.opacity(0.07), in: Capsule())
                .padding(.bottom, 34)

                // Start
                Button {
                    state.startRace()
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "play.fill")
                        Text("START RACE")
                            .font(.system(size: 19, weight: .heavy, design: .rounded))
                            .kerning(2)
                    }
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        LinearGradient(colors: [Color(red: 1.0, green: 0.55, blue: 0.15),
                                                Color(red: 0.92, green: 0.32, blue: 0.05)],
                                       startPoint: .top, endPoint: .bottom),
                        in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                    )
                    .shadow(color: Color(red: 0.95, green: 0.42, blue: 0.10).opacity(0.45), radius: 18, y: 8)
                }
                .padding(.horizontal, 34)
                .padding(.bottom, 14)

                // Settings
                Button {
                    showSettings = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "gearshape.fill")
                        Text("SETTINGS")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .kerning(1.5)
                    }
                    .foregroundStyle(Color.white.opacity(0.75))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .padding(.horizontal, 34)

                Spacer(minLength: 20)

                Text("Tap the pedals · Hold the clutch to shift · Steer with the wheel")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.30))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)
                    .padding(.bottom, 26)
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
                .environmentObject(state)
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject private var state: GameState
    @Environment(\.dismiss) private var dismiss

    init() {}

    var body: some View {
        NavigationStack {
            Form {
                Section("Environment") {
                    Picker("Time of day", selection: $state.timeOfDay) {
                        ForEach(TimeOfDay.allCases) { t in
                            Text(t.rawValue).tag(t)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Vehicle") {
                    Toggle("Headlights", isOn: $state.headlightsOn)
                    Toggle("Rear-view mirror", isOn: $state.showMirror)
                    Toggle("Lane grid", isOn: $state.showGrid)
                    Toggle("Sound effects", isOn: $state.soundOn)
                }

                Section("Controls") {
                    LabeledContent("Steering", value: "On-screen wheel")
                    LabeledContent("Gearbox", value: "6-speed manual")
                    LabeledContent("Clutch", value: "Required to shift")
                }

                Section {
                    Text("Hold the clutch pedal, then tap a gear. Shifting without the clutch grinds and the gear will not engage.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
