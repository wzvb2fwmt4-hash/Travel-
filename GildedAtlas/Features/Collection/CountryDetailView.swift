import SwiftUI
import SwiftData

struct CountryDetailView: View {
    let country: String
    @Query(sort: \VisitedCity.dateVisited) private var allCities: [VisitedCity]
    @State private var showingAddCity = false

    private var cities: [VisitedCity] { allCities.filter { $0.country == country } }
    private var catalogCities: [CatalogCity] { CityCatalog.catalogCities(inCountry: country) }
    private var completion: Double {
        guard !catalogCities.isEmpty else { return cities.isEmpty ? 0 : 1 }
        return min(1, Double(cities.count) / Double(catalogCities.count))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                header
                statsCard
                citiesSection
                stillToCollect
                memoriesSection
            }
            .padding(20)
            .frame(maxWidth: 900)
            .frame(maxWidth: .infinity)
        }
        .paperBackground()
        .navigationTitle(country)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { showingAddCity = true } label: {
                    Label("Collect a city", systemImage: "plus.circle.fill")
                }
            }
        }
        .sheet(isPresented: $showingAddCity) { AddCityView() }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Eyebrow(text: "Country passport")
                Text("\(cities.first?.flag ?? "🏳️")  \(country)")
                    .font(AppFont.display(38)).foregroundStyle(Palette.forest)
                if let first = cities.first {
                    Text("First visited \(first.dateVisited.editorial) · \(first.continent.rawValue)")
                        .foregroundStyle(Palette.mutedInk)
                }
            }
            Spacer()
            StampView(title: country, subtitle: "Passport",
                      date: cities.first?.dateVisited,
                      seed: cities.first?.artSeed ?? 3, size: 118)
        }
    }

    private var statsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 16)], spacing: 16) {
                StatBlock(value: "\(cities.count)", label: "Cities collected")
                StatBlock(value: "\(cities.reduce(0) { $0 + $1.visitCount })", label: "Total visits")
                StatBlock(value: "\(Int(completion * 100))%", label: "Catalogue complete")
            }
            ProgressView(value: completion).tint(Palette.terracotta).scaleEffect(y: 1.6)
            if let first = cities.first {
                CityArtworkView(seed: first.artSeed, height: 130)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
        }
        .editorialCard()
    }

    private var citiesSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(eyebrow: "Collected", title: "Cities in \(country)")
            if cities.isEmpty {
                EmptyStateView(symbol: "mappin.slash", title: "Nothing collected yet",
                               message: "Collect a city in \(country) and it will appear on this page.")
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 240), spacing: 16)], spacing: 16) {
                    ForEach(cities) { city in
                        NavigationLink { CityDetailView(city: city) } label: { CityCard(city: city) }
                            .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var stillToCollect: some View {
        let collected = Set(cities.map(\.catalogID))
        let remaining = catalogCities.filter { !collected.contains($0.id) }
        if !remaining.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(eyebrow: "Still to collect", title: "More of \(country)")
                ForEach(remaining) { city in
                    CatalogCityRow(city: city, badge: "To collect")
                        .editorialCard()
                }
                Button { showingAddCity = true } label: {
                    Label("Collect one of these", systemImage: "seal")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent).tint(Palette.forest)
            }
        }
    }

    @ViewBuilder
    private var memoriesSection: some View {
        let memories = cities.filter { !$0.notes.isEmpty }
        if !memories.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(eyebrow: "From the journal", title: "Memories")
                ForEach(memories) { city in
                    VStack(alignment: .leading, spacing: 6) {
                        Text("\(city.name) · \(city.dateVisited.shortEditorial)")
                            .font(AppFont.display(18)).foregroundStyle(Palette.forest)
                        Text(city.notes).foregroundStyle(Palette.mutedInk)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .editorialCard()
                }
            }
        }
    }
}
