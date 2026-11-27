import SwiftUI

@main
struct SpatterisleApp: App {
    @StateObject private var desk = HighwayDesk(store: .live())
    @Environment(\.scenePhase) private var scenePhase

    init() {
        ReviewLaunch.disableAnimationsIfNeeded()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(desk)
                .onChange(of: scenePhase) { _, phase in
                    if phase == .inactive || phase == .background {
                        desk.flushForSceneChange()
                    }
                }
        }
    }
}
