import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct ProfileView: View {
    @Query(sort: \VisitedCity.dateVisited) private var cities: [VisitedCity]
    @Query(sort: \Trip.startDate, order: .reverse) private var trips: [Trip]
    @Query private var wishlist: [WishlistItem]
    @Environment(\.modelContext) private var context

    @AppStorage("travellerName") private var travellerName = ""
    @AppStorage("showWishlistByDefault") private var showWishlistByDefault = true

    @State private var exporting = false
    @State private var importing = false
    @State private var message: String?
    @State private var confirmingReset = false

    private var stats: TravelStats { TravelStats(cities: cities, trips: trips, wishlist: wishlist) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    totalsCard
                    highlightsCard
                    byYearCard
                    byContinentCard
                    timelineCard
                    achievementsCard
                    postersLink
                    dataCard
                    settingsCard
                }
                .padding(20)
                .frame(maxWidth: 920)
                .frame(maxWidth: .infinity)
            }
            .paperBackground()
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .fileExporter(isPresented: $exporting,
                          document: JSONDocument(data: PassportTransfer.makeExport(
                              cities: cities, trips: trips, wishlist: wishlist)),
                          contentType: .json,
                          defaultFilename: "gilded-atlas-passport") { result in
                switch result {
                case .success: message = "Your passport export was saved."
                case .failure(let error): message = "Export failed: \(error.localizedDescription)"
                }
            }
            .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in
                switch result {
                case .success(let url):
                    let scoped = url.startAccessingSecurityScopedResource()
                    defer { if scoped { url.stopAccessingSecurityScopedResource() } }
                    do {
                        let data = try Data(contentsOf: url)
                        message = try PassportTransfer.importData(
                            data, context: context,
                            existingCities: cities, existingWishlist: wishlist)
                    } catch {
                        message = "Import failed: \(error.localizedDescription)"
                    }
                case .failure(let error):
                    message = "Import failed: \(error.localizedDescription)"
                }
            }
            .alert("Your passport", isPresented: Binding(
                get: { message != nil },
                set: { if !$0 { message = nil } })) {
                Button("OK", role: .cancel) {}
            } message: { Text(message ?? "") }
            .confirmationDialog("Remove all cities, trips and wishlist places?",
                                isPresented: $confirmingReset, titleVisibility: .visible) {
                Button("Delete everything", role: .destructive) { deleteEverything() }
                Button("Keep my passport", role: .cancel) {}
            } message: {
                Text("Export a backup first if you might want this data again. This cannot be undone.")
            }
        }
    }

    private var header: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle().fill(Palette.forest)
                Image(systemName: "globe.europe.africa")
                    .font(.system(size: 30, weight: .light))
                    .foregroundStyle(Palette.ivory)
            }
            .frame(width: 68, height: 68)
            VStack(alignment: .leading, spacing: 4) {
                Eyebrow(text: "Traveller profile")
                Text(travellerName.isEmpty ? "The Traveller" : travellerName)
                    .font(AppFont.display(30)).foregroundStyle(Palette.forest)
                Text("\(stats.worldPercentText) of the world explored")
                    .foregroundStyle(Palette.mutedInk)
            }
            Spacer()
        }
    }

    private var totalsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(eyebrow: "In numbers", title: "The ledger")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 16)], spacing: 18) {
                StatBlock(value: "\(stats.countryCount)", label: "Countries")
                StatBlock(value: "\(stats.cityCount)", label: "Cities")
                StatBlock(value: "\(stats.totalVisits)", label: "City visits")
                StatBlock(value: "\(stats.tripCount)", label: "Trips")
                StatBlock(value: "\(stats.continentCount) / 7", label: "Continents")
                StatBlock(value: "\(wishlist.filter { !$0.isVisited }.count)", label: "Wishlist places")
            }
            ProgressView(value: Double(stats.countryCount),
                         total: Double(TravelStats.totalCountriesInWorld))
                .tint(Palette.terracotta).scaleEffect(y: 1.6)
        }
        .editorialCard()
    }

    private var highlightsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(eyebrow: "Favourites", title: "Most visited")
            if let city = stats.mostVisitedCity {
                NavigationLink { CityDetailView(city: city) } label: {
                    Label("\(city.flag)  \(city.name) — \(city.visitCount) \(city.visitCount == 1 ? "visit" : "visits")",
                          systemImage: "building.2")
                        .foregroundStyle(Palette.forest)
                }
            }
            if let country = stats.mostVisitedCountry {
                NavigationLink { CountryDetailView(country: country.name) } label: {
                    Label("\(country.name) — \(country.visits) city visits", systemImage: "flag")
                        .foregroundStyle(Palette.forest)
                }
            }
            if cities.isEmpty {
                Text("Collect a city and your favourites will appear here.")
                    .foregroundStyle(Palette.mutedInk)
            }
        }
        .editorialCard()
    }

    private var byYearCard: some View {
        let years = stats.citiesPerYear
        let maxCount = max(1, years.map(\.count).max() ?? 1)
        return VStack(alignment: .leading, spacing: 14) {
            SectionHeader(eyebrow: "History", title: "Cities by year")
            if years.isEmpty {
                Text("No cities collected yet.").foregroundStyle(Palette.mutedInk)
            }
            ForEach(Array(years.enumerated()), id: \.offset) { _, entry in
                HStack(spacing: 12) {
                    Text("\(entry.year)")
                        .font(AppFont.display(17)).foregroundStyle(Palette.forest)
                        .frame(width: 52, alignment: .leading)
                    GeometryReader { geo in
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Palette.terracotta.opacity(0.85))
                            .frame(width: geo.size.width * CGFloat(entry.count) / CGFloat(maxCount))
                    }
                    .frame(height: 16)
                    Text("\(entry.count)").foregroundStyle(Palette.mutedInk)
                        .frame(width: 28, alignment: .trailing)
                }
            }
        }
        .editorialCard()
    }

    private var byContinentCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(eyebrow: "By continent", title: "Where you've wandered")
            if stats.countriesPerContinent.isEmpty {
                Text("Nothing here yet.").foregroundStyle(Palette.mutedInk)
            }
            ForEach(Array(stats.countriesPerContinent.enumerated()), id: \.offset) { _, entry in
                HStack {
                    Label(entry.continent.rawValue, systemImage: entry.continent.symbol)
                        .foregroundStyle(Palette.forest)
                    Spacer()
                    Text("\(entry.count) \(entry.count == 1 ? "country" : "countries")")
                        .foregroundStyle(Palette.mutedInk)
                }
            }
        }
        .editorialCard()
    }

    private var timelineCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(eyebrow: "Timeline", title: "The journey so far")
            if cities.isEmpty {
                Text("Your first stamp starts the timeline.").foregroundStyle(Palette.mutedInk)
            }
            ForEach(cities) { city in
                NavigationLink { CityDetailView(city: city) } label: {
                    HStack(spacing: 12) {
                        Text("\(city.dateVisited.year)")
                            .font(AppFont.display(16)).foregroundStyle(Palette.terracotta)
                            .frame(width: 48, alignment: .leading)
                        Circle().fill(Palette.moss).frame(width: 8, height: 8)
                        Text("\(city.flag)  \(city.name), \(city.country)")
                            .foregroundStyle(Palette.forest)
                        Spacer()
                        Text(city.dateVisited.shortEditorial)
                            .font(AppFont.body(13)).foregroundStyle(Palette.mutedInk)
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .editorialCard()
    }

    private var achievementsCard: some View {
        let achievements = stats.achievements
        return VStack(alignment: .leading, spacing: 14) {
            SectionHeader(eyebrow: "Stamps & badges", title: "Achievements")
            Text("\(achievements.filter(\.isUnlocked).count) of \(achievements.count) unlocked")
                .foregroundStyle(Palette.mutedInk)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], spacing: 12) {
                ForEach(achievements) { achievement in
                    VStack(spacing: 7) {
                        Image(systemName: achievement.symbol)
                            .font(.system(size: 26, weight: .light))
                            .foregroundStyle(achievement.isUnlocked ? Palette.terracotta : Palette.sage)
                        Text(achievement.title)
                            .font(AppFont.display(16)).foregroundStyle(Palette.forest)
                            .multilineTextAlignment(.center)
                        Text(achievement.detail)
                            .font(AppFont.body(12)).foregroundStyle(Palette.mutedInk)
                            .multilineTextAlignment(.center)
                        Text(achievement.isUnlocked ? "UNLOCKED" : "LOCKED")
                            .font(AppFont.eyebrow(9)).tracking(1.4)
                            .foregroundStyle(achievement.isUnlocked ? Palette.moss : Palette.mutedInk)
                    }
                    .frame(maxWidth: .infinity, minHeight: 132)
                    .padding(12)
                    .background(achievement.isUnlocked ? Palette.paper : Palette.cream.opacity(0.55),
                                in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Palette.forest.opacity(0.08), lineWidth: 1))
                    .opacity(achievement.isUnlocked ? 1 : 0.75)
                }
            }
        }
        .editorialCard()
    }

    private var postersLink: some View {
        NavigationLink { PostersView(stats: stats) } label: {
            HStack(spacing: 14) {
                Image(systemName: "photo.artframe")
                    .font(.system(size: 26, weight: .light))
                    .foregroundStyle(Palette.terracotta)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Shareable posters").font(AppFont.display(21)).foregroundStyle(Palette.forest)
                    Text("World map, passport, bucket list — as PNG or PDF.")
                        .font(AppFont.body(14)).foregroundStyle(Palette.mutedInk)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(Palette.mutedInk)
            }
            .editorialCard()
        }
        .buttonStyle(.plain)
    }

    private var dataCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(eyebrow: "Your data", title: "Backup & transfer")
            Text("Export everything (except photos) as JSON, or import a previous export. Your passport is stored on this device by default — no account needed.")
                .foregroundStyle(Palette.mutedInk)
            HStack(spacing: 12) {
                Button { exporting = true } label: {
                    Label("Export JSON", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent).tint(Palette.forest)
                Button { importing = true } label: {
                    Label("Import JSON", systemImage: "square.and.arrow.down")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered).tint(Palette.terracotta)
            }
            Button(role: .destructive) { confirmingReset = true } label: {
                Label("Delete all passport data", systemImage: "trash")
            }
        }
        .editorialCard()
    }

    private var settingsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(eyebrow: "Settings", title: "Preferences")
            TextField("Your name (shown on posters)", text: $travellerName)
                .textFieldStyle(.roundedBorder)
            Toggle("Show wishlist places on the Explore map by default",
                   isOn: $showWishlistByDefault)
                .tint(Palette.forest)
            Text("The Gilded Atlas · Original branding and artwork · Data stays on your device unless you export or enable iCloud sync in a future build.")
                .font(AppFont.body(13)).foregroundStyle(Palette.mutedInk)
        }
        .editorialCard()
    }

    private func deleteEverything() {
        cities.forEach { context.delete($0) }
        trips.forEach { context.delete($0) }
        wishlist.forEach { context.delete($0) }
        try? context.save()
        message = "Your passport has been cleared. A fresh page awaits."
    }
}
