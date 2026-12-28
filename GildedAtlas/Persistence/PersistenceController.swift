import Foundation
import SwiftData

/// SwiftData stack. Local-first by design:
///
/// - Default: a local on-disk store. This works everywhere, including
///   free-account sideloaded builds (SideStore / AltStore / Xcode free
///   signing), where iCloud entitlements are not available.
/// - Opt-in: set `useCloudKit` to `true` ONLY after you have a paid Apple
///   Developer account, added the iCloud + CloudKit capability in Xcode,
///   and created the container in the CloudKit dashboard. See README.
///   If CloudKit container creation fails for any reason we fall back to
///   the local store instead of crashing.
enum PersistenceController {
    /// Flip to `true` only with a paid developer account + iCloud capability.
    static let useCloudKit = false
    static let cloudKitContainerID = "iCloud.com.angelo.traveljournal"

    static let schema = Schema([VisitedCity.self, Trip.self, JournalEntry.self, WishlistItem.self])

    static func makeContainer() -> ModelContainer {
        if useCloudKit {
            let cloudConfig = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: false,
                cloudKitDatabase: .private(cloudKitContainerID)
            )
            if let container = try? ModelContainer(for: schema, configurations: [cloudConfig]) {
                return container
            }
            // Fall through to local store — never crash over sync.
        }
        let localConfig = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [localConfig])
        } catch {
            // Last resort so the app still launches (data won't persist).
            let memoryConfig = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            return try! ModelContainer(for: schema, configurations: [memoryConfig])
        }
    }
}
