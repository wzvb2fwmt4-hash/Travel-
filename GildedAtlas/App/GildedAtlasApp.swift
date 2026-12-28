import SwiftUI
import SwiftData

@main
struct GildedAtlasApp: App {
    private let container = PersistenceController.makeContainer()

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(container)
    }
}
