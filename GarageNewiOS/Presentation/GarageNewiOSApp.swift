import SwiftUI
import SwiftData

@main
struct GarageNewiOSApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(AppContainer.shared.modelContainer)
    }
}
