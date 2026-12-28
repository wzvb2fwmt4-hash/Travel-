import SwiftUI
import SwiftData

/// Search the built-in catalogue and collect a city, or add a custom place.
struct AddCityView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var visited: [VisitedCity]

    @State private var query = ""
    @State private var selected: CatalogCity?
    @State private var dateVisited = Date()
    @State private var rating = 0
    @State private var notes = ""
    @State private var showingCustom = false

    // Custom-place fields
    @State private var customName = ""
    @State private var customCountry = ""
    @State private var customContinent: Continent = .europe
    @State private var customLatitude = ""
    @State private var customLongitude = ""

    private var collectedIDs: Set<String> { Set(visited.map(\.catalogID)) }

    var body: some View {
        NavigationStack {
            Group {
                if showingCustom {
                    customForm
                } else if let selected {
                    detailForm(for: selected)
                } else {
                    catalogList
                }
            }
            .paperBackground()
            .navigationTitle(showingCustom ? "Custom place" : (selected?.name ?? "Collect a city"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                if selected != nil || showingCustom {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Back") { selected = nil; showingCustom = false }
                    }
                }
            }
        }
    }

    private var catalogList: some View {
        List {
            Section {
                Button {
                    showingCustom = true
                } label: {
                    Label("Add a custom place not in the catalogue", systemImage: "mappin.and.ellipse")
                        .foregroundStyle(Palette.terracotta)
                }
            }
            Section("Catalogue · \(CityCatalog.all.count) cities") {
                ForEach(CityCatalog.search(query)) { city in
                    Button { selected = city } label: {
                        CatalogCityRow(city: city,
                                       badge: collectedIDs.contains(city.id) ? "Collected" : nil)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .searchable(text: $query, prompt: "Search cities, countries, landmarks")
    }

    private func detailForm(for city: CatalogCity) -> some View {
        Form {
            Section {
                CityArtworkView(seed: city.artSeed, height: 140)
                    .listRowInsets(EdgeInsets())
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(city.flag)  \(city.name), \(city.country)")
                        .font(AppFont.display(22)).foregroundStyle(Palette.forest)
                    Text(city.tagline).foregroundStyle(Palette.mutedInk)
                    Text("Don't miss: \(city.landmark)")
                        .font(AppFont.body(14)).foregroundStyle(Palette.terracotta)
                }
            }
            Section("Your visit") {
                DatePicker("Date visited", selection: $dateVisited, displayedComponents: .date)
                HStack {
                    Text("Your rating")
                    Spacer()
                    RatingView(rating: $rating)
                }
                TextField("A memory from this city…", text: $notes, axis: .vertical)
                    .lineLimit(3...6)
            }
            Section {
                Button {
                    if let existing = visited.first(where: { $0.catalogID == city.id }) {
                        existing.visitCount += 1
                        existing.dateVisited = max(existing.dateVisited, dateVisited)
                        if rating > 0 { existing.rating = rating }
                        if !notes.isEmpty { existing.notes = notes }
                    } else {
                        context.insert(VisitedCity(catalog: city, dateVisited: dateVisited,
                                                   notes: notes, rating: rating))
                    }
                    try? context.save()
                    dismiss()
                } label: {
                    Label(collectedIDs.contains(city.id) ? "Record another visit" : "Collect this stamp",
                          systemImage: "seal.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(Palette.forest)
            }
        }
        .scrollContentBackground(.hidden)
    }

    private var customForm: some View {
        Form {
            Section("Place") {
                TextField("City / place name", text: $customName)
                TextField("Country", text: $customCountry)
                Picker("Continent", selection: $customContinent) {
                    ForEach(Continent.allCases) { Text($0.rawValue).tag($0) }
                }
            }
            Section("Coordinates (optional, for the map)") {
                TextField("Latitude, e.g. 48.85", text: $customLatitude)
                    .keyboardType(.numbersAndPunctuation)
                TextField("Longitude, e.g. 2.35", text: $customLongitude)
                    .keyboardType(.numbersAndPunctuation)
            }
            Section("Your visit") {
                DatePicker("Date visited", selection: $dateVisited, displayedComponents: .date)
                HStack { Text("Your rating"); Spacer(); RatingView(rating: $rating) }
                TextField("A memory from this place…", text: $notes, axis: .vertical)
                    .lineLimit(3...6)
            }
            Section {
                Button {
                    let city = VisitedCity(
                        customName: customName.trimmingCharacters(in: .whitespaces),
                        country: customCountry.trimmingCharacters(in: .whitespaces),
                        continent: customContinent,
                        latitude: Double(customLatitude) ?? 0,
                        longitude: Double(customLongitude) ?? 0,
                        dateVisited: dateVisited)
                    city.rating = rating
                    city.notes = notes
                    context.insert(city)
                    try? context.save()
                    dismiss()
                } label: {
                    Label("Collect this stamp", systemImage: "seal.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(Palette.forest)
                .disabled(customName.trimmingCharacters(in: .whitespaces).isEmpty
                          || customCountry.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .scrollContentBackground(.hidden)
    }
}
