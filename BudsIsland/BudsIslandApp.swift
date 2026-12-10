import SwiftUI

@main
struct BudsIslandApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var audioRouteManager = AudioRouteManager(
        launchInDemoPopup: CommandLine.arguments.contains("--demo-popup")
    )

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(audioRouteManager)
                .onChange(of: scenePhase) { _, newPhase in
                    if newPhase == .active {
                        audioRouteManager.handleAppDidBecomeActive()
                    }
                }
        }
    }
}
