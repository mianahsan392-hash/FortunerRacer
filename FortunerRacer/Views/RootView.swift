import SwiftUI

struct RootView: View {
    @EnvironmentObject private var state: GameState

    init() {}

    var body: some View {
        ZStack {
            switch state.phase {
            case .home:
                HomeView()
                    .transition(.opacity)
            case .playing, .paused:
                DriveView()
                    .transition(.opacity)
            case .gameOver:
                GameOverView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: state.phase)
        .ignoresSafeArea()
    }
}
