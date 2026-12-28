import SwiftUI
import SwiftData

struct JournalView: View {
    @Query(sort: \Trip.startDate, order: .reverse) private var trips: [Trip]
    @State private var showingAddTrip = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    SectionHeader(eyebrow: "Travel journal", title: "Trips & tales")
                    Text("Add past journeys from memory, or start a new chapter while you're away.")
                        .foregroundStyle(Palette.mutedInk)
                    if trips.isEmpty {
                        EmptyStateView(symbol: "book.closed", title: "No trips recorded",
                                       message: "Your first journey — past or future — starts with one entry.")
                    } else {
                        ForEach(trips) { trip in
                            NavigationLink { TripDetailView(trip: trip) } label: {
                                TripCard(trip: trip)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    Button { showingAddTrip = true } label: {
                        Label("Add a trip", systemImage: "plus")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent).tint(Palette.forest)
                }
                .padding(20)
                .frame(maxWidth: 900)
                .frame(maxWidth: .infinity)
            }
            .paperBackground()
            .navigationTitle("Journal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showingAddTrip = true } label: {
                        Label("Add a trip", systemImage: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showingAddTrip) { TripFormView(trip: nil) }
        }
    }
}

struct TripCard: View {
    let trip: Trip
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            MemoryPhotoView(photoData: trip.photoData,
                            artSeed: abs(trip.name.hashValue % 997), height: 150)
            VStack(alignment: .leading, spacing: 6) {
                Eyebrow(text: "\(trip.startDate.shortEditorial) – \(trip.endDate.shortEditorial) · \(trip.durationDays) days")
                Text(trip.name).font(AppFont.display(26)).foregroundStyle(Palette.forest)
                if !trip.cityNames.isEmpty {
                    Text(trip.cityNames.joined(separator: "  →  "))
                        .font(AppFont.body(15, weight: .medium)).foregroundStyle(Palette.terracotta)
                }
                if !trip.notes.isEmpty {
                    Text(trip.notes).foregroundStyle(Palette.mutedInk).lineLimit(2)
                }
                Text("\(trip.entries.count) journal \(trip.entries.count == 1 ? "entry" : "entries")")
                    .font(AppFont.eyebrow(10)).tracking(1.2).foregroundStyle(Palette.mutedInk)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Palette.paper, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous)
            .stroke(Palette.forest.opacity(0.10), lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: Palette.forest.opacity(0.07), radius: 12, y: 5)
    }
}

/// Add a new trip, or edit an existing one (`trip != nil`).
struct TripFormView: View {
    let trip: Trip?
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \VisitedCity.name) private var visitedCities: [VisitedCity]

    @State private var name = ""
    @State private var startDate = Date()
    @State private var endDate = Date()
    @State private var notes = ""
    @State private var selectedCities: Set<String> = []
    @State private var customCities = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Trip") {
                    TextField("Trip name, e.g. Iberian Spring", text: $name)
                    DatePicker("Starts", selection: $startDate, displayedComponents: .date)
                    DatePicker("Ends", selection: $endDate, displayedComponents: .date)
                    TextField("Notes", text: $notes, axis: .vertical).lineLimit(3...6)
                }
                Section("Cities visited (from your collection)") {
                    if visitedCities.isEmpty {
                        Text("Collect cities first, or type them below.")
                            .foregroundStyle(Palette.mutedInk)
                    }
                    ForEach(visitedCities) { city in
                        Toggle("\(city.flag)  \(city.name), \(city.country)",
                               isOn: Binding(
                                   get: { selectedCities.contains(city.name) },
                                   set: { on in
                                       if on { selectedCities.insert(city.name) }
                                       else { selectedCities.remove(city.name) }
                                   }))
                            .tint(Palette.forest)
                    }
                }
                Section("Other cities (comma separated)") {
                    TextField("e.g. Sintra, Óbidos", text: $customCities)
                }
                Section {
                    Button(trip == nil ? "Save trip" : "Save changes") { save() }
                        .frame(maxWidth: .infinity)
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .scrollContentBackground(.hidden)
            .paperBackground()
            .navigationTitle(trip == nil ? "Add a trip" : "Edit trip")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onAppear {
                if let trip {
                    name = trip.name
                    startDate = trip.startDate
                    endDate = trip.endDate
                    notes = trip.notes
                    selectedCities = Set(trip.cityNames)
                }
            }
        }
    }

    private func save() {
        let typed = customCities.split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        // Preserve a sensible route order: collection order, then typed cities.
        var ordered = visitedCities.map(\.name).filter { selectedCities.contains($0) }
        for city in typed where !ordered.contains(city) { ordered.append(city) }
        let countries = Array(Set(visitedCities.filter { selectedCities.contains($0.name) }
            .map(\.country))).sorted()

        if let trip {
            trip.name = name.trimmingCharacters(in: .whitespaces)
            trip.startDate = startDate
            trip.endDate = max(endDate, startDate)
            trip.notes = notes
            trip.cityNames = ordered
            trip.countryNames = countries
        } else {
            context.insert(Trip(name: name.trimmingCharacters(in: .whitespaces),
                                startDate: startDate, endDate: max(endDate, startDate),
                                notes: notes, cityNames: ordered, countryNames: countries))
        }
        try? context.save()
        dismiss()
    }
}
