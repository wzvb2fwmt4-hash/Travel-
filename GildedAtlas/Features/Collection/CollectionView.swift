import SwiftUI
import SwiftData

struct CollectionView: View {
    @Query(sort: \VisitedCity.dateVisited, order: .reverse) private var cities: [VisitedCity]
    @State private var segment = 0   // 0 cities, 1 countries
    @State private var query = ""
    @State private var showingAddCity = false

    private var filteredCities: [VisitedCity] {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !q.isEmpty else { return cities }
        return cities.filter {
            $0.name.lowercased().contains(q) || $0.country.lowercased().contains(q)
                || $0.landmark.lowercased().contains(q)
        }
    }

    private var countries: [(name: String, cities: [VisitedCity])] {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        let grouped = Dictionary(grouping: cities, by: \.country)
        return grouped
            .filter { q.isEmpty || $0.key.lowercased().contains(q) }
            .map { (name: $0.key, cities: $0.value.sorted { $0.dateVisited < $1.dateVisited }) }
            .sorted { $0.name < $1.name }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    SectionHeader(eyebrow: "The collection",
                                  title: segment == 0 ? "\(cities.count) city stamps" : "\(countries.count) country pages")
                    Picker("View", selection: $segment) {
                        Text("Cities").tag(0)
                        Text("Countries").tag(1)
                    }
                    .pickerStyle(.segmented)

                    if cities.isEmpty {
                        EmptyStateView(symbol: "seal", title: "Your passport is blank — for now",
                                       message: "Collect your first city and its stamp will appear here.")
                        Button { showingAddCity = true } label: {
                            Label("Collect a city", systemImage: "plus")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent).tint(Palette.forest)
                    } else if segment == 0 {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 240), spacing: 16)], spacing: 16) {
                            ForEach(filteredCities) { city in
                                NavigationLink { CityDetailView(city: city) } label: {
                                    CityCard(city: city)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    } else {
                        VStack(spacing: 14) {
                            ForEach(Array(countries.enumerated()), id: \.offset) { _, country in
                                NavigationLink {
                                    CountryDetailView(country: country.name)
                                } label: {
                                    countryRow(country)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(20)
                .frame(maxWidth: 1000)
                .frame(maxWidth: .infinity)
            }
            .paperBackground()
            .navigationTitle("Collection")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $query, prompt: "Search your collection")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showingAddCity = true } label: {
                        Label("Collect a city", systemImage: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showingAddCity) { AddCityView() }
        }
    }

    private func countryRow(_ country: (name: String, cities: [VisitedCity])) -> some View {
        let first = country.cities.first
        let catalogCount = max(1, CityCatalog.catalogCities(inCountry: country.name).count)
        let completion = min(1.0, Double(country.cities.count) / Double(catalogCount))
        return HStack(spacing: 16) {
            Text(first?.flag ?? "🏳️").font(.system(size: 40))
            VStack(alignment: .leading, spacing: 4) {
                Text(country.name).font(AppFont.display(22)).foregroundStyle(Palette.forest)
                Text(country.cities.map(\.name).joined(separator: " · "))
                    .font(AppFont.body(13)).foregroundStyle(Palette.mutedInk).lineLimit(2)
                ProgressView(value: completion).tint(Palette.terracotta)
                Text("\(Int(completion * 100))% of catalogue cities collected")
                    .font(AppFont.eyebrow(9)).tracking(1.2).foregroundStyle(Palette.mutedInk)
            }
            Spacer()
            StampView(title: country.name, subtitle: "Passport",
                      date: first?.dateVisited, seed: first?.artSeed ?? 0, size: 76)
        }
        .editorialCard()
    }
}
