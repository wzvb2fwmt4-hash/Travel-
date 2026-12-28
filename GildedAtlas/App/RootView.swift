import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var context

    var body: some View {
        TabView {
            ExploreView()
                .tabItem { Label("Explore", systemImage: "globe.europe.africa") }
            CollectionView()
                .tabItem { Label("Collection", systemImage: "seal") }
            JournalView()
                .tabItem { Label("Journal", systemImage: "book.closed") }
            WishlistView()
                .tabItem { Label("Wishlist", systemImage: "sparkles") }
            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.crop.circle") }
        }
        .tint(Palette.forest)
        .task { SeedData.seedIfNeeded(context: context) }
    }
}
