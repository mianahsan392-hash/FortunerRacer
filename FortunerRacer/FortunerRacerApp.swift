import SwiftUI

@main
struct FortunerRacerApp: App {
    @StateObject private var state = GameState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(state)
                .preferredColorScheme(.dark)
                .statusBarHidden(true)
        }
    }
}
