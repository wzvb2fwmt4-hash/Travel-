import SwiftUI
import SwiftData
import MapKit

struct WishlistView: View {
    @Query(sort: \WishlistItem.createdAt) private var items: [WishlistItem]
    @Environment(\.modelContext) private var context
    @State private var showingAdd = false
    @State private var message: String?

    private var active: [WishlistItem] { items.filter { !$0.isVisited } }
    private var visitedItems: [WishlistItem] { items.filter { $0.isVisited } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    SectionHeader(eyebrow: "Bucket list", title: "Places calling")
                    Text("\(active.count) destinations waiting. Mark one visited and it becomes a stamp in your collection.")
                        .foregroundStyle(Palette.mutedInk)

                    if !active.isEmpty {
                        wishlistMap
                    }

                    if items.isEmpty {
                        EmptyStateView(symbol: "sparkles", title: "No dreams saved yet",
                                       message: "Add the cities, countries and landmarks you want to see next.")
                    }

                    ForEach(Continent.allCases) { continent in
                        let group = active.filter { $0.continent == continent }
                            .sorted { $0.priority > $1.priority }
                        if !group.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Label(continent.rawValue, systemImage: continent.symbol)
                                    .font(AppFont.display(22)).foregroundStyle(Palette.forest)
                                ForEach(group) { item in
                                    wishlistRow(item)
                                }
                            }
                        }
                    }

                    if !visitedItems.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(eyebrow: "Dreamt, then done", title: "Visited from the wishlist")
                            ForEach(visitedItems) { item in
                                HStack {
                                    Image(systemName: "checkmark.seal.fill")
                                        .foregroundStyle(Palette.moss)
                                    Text("\(item.flag)  \(item.name), \(item.country)")
                                        .foregroundStyle(Palette.forest)
                                    Spacer()
                                    Button("Restore") {
                                        item.isVisited = false
                                        try? context.save()
                                    }
                                    .font(AppFont.body(13, weight: .semibold))
                                }
                                .editorialCard()
                            }
                        }
                    }

                    Button { showingAdd = true } label: {
                        Label("Add to wishlist", systemImage: "plus")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent).tint(Palette.forest)
                }
                .padding(20)
                .frame(maxWidth: 900)
                .frame(maxWidth: .infinity)
            }
            .paperBackground()
            .navigationTitle("Wishlist")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showingAdd = true } label: {
                        Label("Add to wishlist", systemImage: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showingAdd) { AddWishlistView() }
            .alert("Wishlist", isPresented: Binding(
                get: { message != nil },
                set: { if !$0 { message = nil } })) {
                Button("Lovely", role: .cancel) {}
            } message: {
                Text(message ?? "")
            }
        }
    }

    private var wishlistMap: some View {
        Map(initialPosition: .region(MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 28, longitude: 12),
            span: MKCoordinateSpan(latitudeDelta: 85, longitudeDelta: 120)))) {
            ForEach(active.filter { $0.latitude != 0 || $0.longitude != 0 }) { item in
                Marker(item.name, systemImage: "sparkles",
                       coordinate: CLLocationCoordinate2D(latitude: item.latitude, longitude: item.longitude))
                    .tint(Palette.terracotta)
            }
        }
        .mapStyle(.standard(elevation: .flat, emphasis: .muted, pointsOfInterest: .excludingAll))
        .frame(height: 260)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private func wishlistRow(_ item: WishlistItem) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Eyebrow(text: "\(item.kind.rawValue) · \(priorityLabel(item.priority))")
                    Text("\(item.flag)  \(item.name)")
                        .font(AppFont.display(24)).foregroundStyle(Palette.forest)
                    Text(item.country + (item.landmark.isEmpty ? "" : " · \(item.landmark)"))
                        .foregroundStyle(Palette.mutedInk)
                    if !item.notes.isEmpty {
                        Text(item.notes).font(AppFont.body(14)).foregroundStyle(Palette.mutedInk)
                    }
                }
                Spacer()
                StampView(title: item.name, subtitle: "One day", date: nil,
                          seed: abs(item.name.hashValue % 997), size: 72)
                    .opacity(0.55)
            }
            HStack(spacing: 12) {
                Button {
                    markVisited(item)
                } label: {
                    Label("Mark visited", systemImage: "seal.fill")
                }
                .buttonStyle(.borderedProminent).tint(Palette.forest)
                NavigationLink {
                    EditWishlistView(item: item)
                } label: { Label("Edit", systemImage: "pencil") }
                .buttonStyle(.bordered)
                Spacer()
                Button(role: .destructive) {
                    context.delete(item)
                    try? context.save()
                } label: { Image(systemName: "trash") }
                .buttonStyle(.bordered)
            }
        }
        .editorialCard()
    }

    private func priorityLabel(_ priority: Int) -> String {
        switch priority {
        case 3: "Next up"
        case 2: "Soon"
        default: "Someday"
        }
    }

    private func markVisited(_ item: WishlistItem) {
        item.isVisited = true
        if let catalog = CityCatalog.city(id: item.catalogID) {
            context.insert(VisitedCity(catalog: catalog, notes: item.notes))
        } else {
            let city = VisitedCity(customName: item.name, country: item.country,
                                   continent: item.continent,
                                   latitude: item.latitude, longitude: item.longitude)
            city.flag = item.flag
            city.landmark = item.landmark
            city.notes = item.notes
            context.insert(city)
        }
        try? context.save()
        message = "\(item.name) is now a stamp in your collection. Congratulations, traveller."
    }
}

struct AddWishlistView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var existing: [WishlistItem]
    @State private var query = ""
    @State private var selected: CatalogCity?
    @State private var kind: WishlistKind = .city
    @State private var priority = 2
    @State private var notes = ""
    @State private var showingCustom = false
    @State private var customName = ""
    @State private var customCountry = ""
    @State private var customContinent: Continent = .europe
    @State private var customLandmark = ""

    var body: some View {
        NavigationStack {
            Group {
                if showingCustom {
                    customForm
                } else if let selected {
                    detailForm(for: selected)
                } else {
                    List {
                        Section {
                            Button { showingCustom = true } label: {
                                Label("Add a custom destination", systemImage: "mappin.and.ellipse")
                                    .foregroundStyle(Palette.terracotta)
                            }
                        }
                        Section("Catalogue") {
                            ForEach(CityCatalog.search(query)) { city in
                                Button { selected = city } label: {
                                    CatalogCityRow(city: city,
                                                   badge: existing.contains { $0.catalogID == city.id && !$0.isVisited }
                                                       ? "Saved" : nil)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .searchable(text: $query, prompt: "Search destinations")
                }
            }
            .paperBackground()
            .navigationTitle("Add to wishlist")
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

    private func detailForm(for city: CatalogCity) -> some View {
        Form {
            Section {
                CityArtworkView(seed: city.artSeed, height: 130).listRowInsets(EdgeInsets())
                Text("\(city.flag)  \(city.name), \(city.country)")
                    .font(AppFont.display(22)).foregroundStyle(Palette.forest)
                Text(city.tagline).foregroundStyle(Palette.mutedInk)
            }
            Section("Dream details") {
                Picker("Kind", selection: $kind) {
                    ForEach(WishlistKind.allCases) { Text($0.rawValue).tag($0) }
                }
                Picker("Priority", selection: $priority) {
                    Text("Someday").tag(1)
                    Text("Soon").tag(2)
                    Text("Next up").tag(3)
                }
                TextField("Why this place?", text: $notes, axis: .vertical).lineLimit(3...6)
            }
            Section {
                Button {
                    context.insert(WishlistItem(catalog: city, kind: kind, notes: notes, priority: priority))
                    try? context.save()
                    dismiss()
                } label: {
                    Label("Save to wishlist", systemImage: "sparkles").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent).tint(Palette.forest)
            }
        }
        .scrollContentBackground(.hidden)
    }

    private var customForm: some View {
        Form {
            Section("Destination") {
                TextField("Name", text: $customName)
                TextField("Country", text: $customCountry)
                TextField("Landmark (optional)", text: $customLandmark)
                Picker("Continent", selection: $customContinent) {
                    ForEach(Continent.allCases) { Text($0.rawValue).tag($0) }
                }
                Picker("Kind", selection: $kind) {
                    ForEach(WishlistKind.allCases) { Text($0.rawValue).tag($0) }
                }
                Picker("Priority", selection: $priority) {
                    Text("Someday").tag(1)
                    Text("Soon").tag(2)
                    Text("Next up").tag(3)
                }
                TextField("Why this place?", text: $notes, axis: .vertical).lineLimit(3...6)
            }
            Section {
                Button {
                    context.insert(WishlistItem(
                        customName: customName.trimmingCharacters(in: .whitespaces),
                        country: customCountry.trimmingCharacters(in: .whitespaces),
                        continent: customContinent, kind: kind,
                        landmark: customLandmark, notes: notes, priority: priority))
                    try? context.save()
                    dismiss()
                } label: {
                    Label("Save to wishlist", systemImage: "sparkles").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent).tint(Palette.forest)
                .disabled(customName.trimmingCharacters(in: .whitespaces).isEmpty
                          || customCountry.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .scrollContentBackground(.hidden)
    }
}

struct EditWishlistView: View {
    @Bindable var item: WishlistItem
    @Environment(\.modelContext) private var context
    var body: some View {
        Form {
            Section("Destination") {
                TextField("Name", text: $item.name)
                TextField("Country", text: $item.country)
                TextField("Landmark", text: $item.landmark)
            }
            Section("Dream details") {
                Picker("Priority", selection: $item.priority) {
                    Text("Someday").tag(1)
                    Text("Soon").tag(2)
                    Text("Next up").tag(3)
                }
                TextField("Why this place?", text: $item.notes, axis: .vertical)
                    .lineLimit(3...8)
            }
        }
        .scrollContentBackground(.hidden)
        .paperBackground()
        .navigationTitle("Edit wishlist place")
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear { try? context.save() }
    }
}
