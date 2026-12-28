import SwiftUI
import SwiftData
import PhotosUI
import MapKit

struct TripDetailView: View {
    @Bindable var trip: Trip
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var showingEdit = false
    @State private var showingAddEntry = false
    @State private var photoItem: PhotosPickerItem?
    @State private var confirmingDelete = false

    private var sortedEntries: [JournalEntry] {
        trip.entries.sorted { $0.date < $1.date }
    }

    /// Route coordinates resolved from the catalogue by city name.
    private var routeCoordinates: [CLLocationCoordinate2D] {
        trip.cityNames.compactMap { name in
            CityCatalog.city(named: name).map {
                CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude)
            }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                MemoryPhotoView(photoData: trip.photoData,
                                artSeed: abs(trip.name.hashValue % 997), height: 240)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

                VStack(alignment: .leading, spacing: 6) {
                    Eyebrow(text: "\(trip.startDate.editorial) – \(trip.endDate.editorial) · \(trip.durationDays) days")
                    Text(trip.name).font(AppFont.display(36)).foregroundStyle(Palette.forest)
                    if !trip.cityNames.isEmpty {
                        Text(trip.cityNames.joined(separator: "  →  "))
                            .font(AppFont.body(16, weight: .medium)).foregroundStyle(Palette.terracotta)
                    }
                    if !trip.notes.isEmpty {
                        Text(trip.notes).foregroundStyle(Palette.mutedInk)
                    }
                }

                if routeCoordinates.count >= 2 {
                    routeMap
                } else if routeCoordinates.count == 1, let only = routeCoordinates.first {
                    Map(initialPosition: .region(MKCoordinateRegion(
                        center: only,
                        span: MKCoordinateSpan(latitudeDelta: 2, longitudeDelta: 2)))) {
                        Marker(trip.cityNames.first ?? trip.name, coordinate: only)
                            .tint(Palette.forest)
                    }
                    .mapStyle(.standard(elevation: .flat, emphasis: .muted))
                    .frame(height: 240)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                }

                timeline
                photoSection
            }
            .padding(20)
            .frame(maxWidth: 880)
            .frame(maxWidth: .infinity)
        }
        .paperBackground()
        .navigationTitle(trip.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button { showingEdit = true } label: { Label("Edit trip", systemImage: "pencil") }
                    Button { showingAddEntry = true } label: { Label("Add journal entry", systemImage: "plus") }
                    Button(role: .destructive) { confirmingDelete = true } label: {
                        Label("Delete trip", systemImage: "trash")
                    }
                } label: { Image(systemName: "ellipsis.circle") }
            }
        }
        .sheet(isPresented: $showingEdit) { TripFormView(trip: trip) }
        .sheet(isPresented: $showingAddEntry) { NavigationStack { JournalEntryFormView(trip: trip, entry: nil) } }
        .confirmationDialog("Delete this trip and its journal entries?",
                            isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Delete trip", role: .destructive) {
                context.delete(trip)
                try? context.save()
                dismiss()
            }
            Button("Keep it", role: .cancel) {}
        }
        .onChange(of: photoItem) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                    trip.photoData = data
                    try? context.save()
                }
            }
        }
    }

    private var routeMap: some View {
        Map(initialPosition: .automatic) {
            MapPolyline(coordinates: routeCoordinates)
                .stroke(Palette.terracotta, style: StrokeStyle(lineWidth: 3, dash: [7, 5]))
            ForEach(Array(zip(trip.cityNames, routeCoordinates).enumerated()), id: \.offset) { entry in
                Marker(entry.element.0, coordinate: entry.element.1).tint(Palette.forest)
            }
        }
        .mapStyle(.standard(elevation: .flat, emphasis: .muted, pointsOfInterest: .excludingAll))
        .frame(height: 280)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var timeline: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                SectionHeader(eyebrow: "Day by day", title: "Timeline")
                Button { showingAddEntry = true } label: {
                    Label("Add entry", systemImage: "plus.circle.fill")
                }
                .tint(Palette.terracotta)
            }
            if sortedEntries.isEmpty {
                EmptyStateView(symbol: "text.book.closed", title: "No entries yet",
                               message: "Add a dated entry for each day worth remembering.")
            } else {
                ForEach(sortedEntries) { entry in
                    HStack(alignment: .top, spacing: 14) {
                        VStack(spacing: 0) {
                            Circle().fill(Palette.terracotta).frame(width: 11, height: 11)
                            Rectangle().fill(Palette.sage.opacity(0.6)).frame(width: 2)
                                .frame(minHeight: 44)
                        }
                        VStack(alignment: .leading, spacing: 5) {
                            Eyebrow(text: entry.date.editorial + (entry.placeName.isEmpty ? "" : " · \(entry.placeName)"))
                            Text(entry.title).font(AppFont.display(20)).foregroundStyle(Palette.forest)
                            if !entry.body.isEmpty {
                                Text(entry.body).foregroundStyle(Palette.mutedInk)
                            }
                            HStack(spacing: 14) {
                                NavigationLink {
                                    JournalEntryFormView(trip: trip, entry: entry)
                                } label: { Label("Edit", systemImage: "pencil") }
                                Button(role: .destructive) {
                                    context.delete(entry)
                                    try? context.save()
                                } label: { Label("Delete", systemImage: "trash") }
                            }
                            .font(AppFont.body(13, weight: .semibold))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .editorialCard()
                    }
                }
            }
        }
    }

    private var photoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(eyebrow: "Photograph", title: "Trip cover photo")
            HStack(spacing: 12) {
                PhotosPicker(selection: $photoItem, matching: .images) {
                    Label(trip.photoData == nil ? "Choose photo" : "Replace photo",
                          systemImage: "photo.on.rectangle")
                }
                .buttonStyle(.borderedProminent).tint(Palette.terracotta)
                if trip.photoData != nil {
                    Button(role: .destructive) {
                        trip.photoData = nil
                        try? context.save()
                    } label: { Label("Remove", systemImage: "trash") }
                    .buttonStyle(.bordered)
                }
            }
        }
        .editorialCard()
    }
}

/// Add or edit one dated journal entry. Used as a sheet (add) and pushed (edit).
struct JournalEntryFormView: View {
    let trip: Trip
    let entry: JournalEntry?
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var date = Date()
    @State private var title = ""
    @State private var bodyText = ""
    @State private var placeName = ""

    // No NavigationStack here: presented as a sheet (wrapped by the caller)
    // when adding, and pushed onto the journal stack when editing.
    var body: some View {
            Form {
                Section("Entry") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    TextField("Title", text: $title)
                    TextField("Place (optional)", text: $placeName)
                    TextField("What happened?", text: $bodyText, axis: .vertical)
                        .lineLimit(5...12)
                }
                Section {
                    Button(entry == nil ? "Save entry" : "Save changes") {
                        if let entry {
                            entry.date = date; entry.title = title
                            entry.body = bodyText; entry.placeName = placeName
                        } else {
                            let newEntry = JournalEntry(date: date, title: title,
                                                        body: bodyText, placeName: placeName)
                            newEntry.trip = trip
                            context.insert(newEntry)
                        }
                        try? context.save()
                        dismiss()
                    }
                    .frame(maxWidth: .infinity)
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .scrollContentBackground(.hidden)
            .paperBackground()
            .navigationTitle(entry == nil ? "New entry" : "Edit entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onAppear {
                if let entry {
                    date = entry.date; title = entry.title
                    bodyText = entry.body; placeName = entry.placeName
                } else {
                    date = trip.startDate
                }
            }
        }
}
