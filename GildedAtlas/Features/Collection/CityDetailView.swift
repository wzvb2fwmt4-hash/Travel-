import SwiftUI
import SwiftData
import PhotosUI
import MapKit

struct CityDetailView: View {
    @Bindable var city: VisitedCity
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var photoItem: PhotosPickerItem?
    @State private var newPlace = ""
    @State private var confirmingDelete = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                ZStack(alignment: .bottomTrailing) {
                    MemoryPhotoView(photoData: city.photoData, artSeed: city.artSeed, height: 260)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    StampView(title: city.name, subtitle: city.country,
                              date: city.dateVisited, seed: city.artSeed, size: 112)
                        .padding(10)
                        .background(Circle().fill(Palette.paper.opacity(0.65)))
                        .padding(10)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Eyebrow(text: "\(city.continent.rawValue) · \(city.landmark)")
                    Text("\(city.flag)  \(city.name)")
                        .font(AppFont.display(38)).foregroundStyle(Palette.forest)
                    if !city.tagline.isEmpty {
                        Text(city.tagline).font(AppFont.body(16)).foregroundStyle(Palette.mutedInk)
                    }
                }

                detailsCard
                notesCard
                favouritePlacesCard
                photoCard
                if city.latitude != 0 || city.longitude != 0 {
                    mapCard
                }
                NavigationLink {
                    CountryDetailView(country: city.country)
                } label: {
                    Label("Open the \(city.country) passport page", systemImage: "book.closed")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered).tint(Palette.forest)
            }
            .padding(20)
            .frame(maxWidth: 860)
            .frame(maxWidth: .infinity)
        }
        .paperBackground()
        .navigationTitle(city.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button(role: .destructive) { confirmingDelete = true } label: {
                        Label("Remove from collection", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .confirmationDialog("Remove \(city.name) from your collection?",
                            isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Remove stamp", role: .destructive) {
                context.delete(city)
                try? context.save()
                dismiss()
            }
            Button("Keep it", role: .cancel) {}
        }
        .onChange(of: photoItem) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                    city.photoData = data
                    try? context.save()
                }
            }
        }
    }

    private var detailsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(eyebrow: "Passport entry", title: "The details")
            DatePicker("Date visited", selection: $city.dateVisited, displayedComponents: .date)
                .onChange(of: city.dateVisited) { _, _ in try? context.save() }
            Stepper("Visits: \(city.visitCount)", value: $city.visitCount, in: 1...999)
                .onChange(of: city.visitCount) { _, _ in try? context.save() }
            HStack {
                Text("Your rating")
                Spacer()
                RatingView(rating: $city.rating)
                    .onChange(of: city.rating) { _, _ in try? context.save() }
            }
        }
        .editorialCard()
    }

    private var notesCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(eyebrow: "Memory", title: "Notes")
            TextField("What will you want to remember about \(city.name)?",
                      text: $city.notes, axis: .vertical)
                .lineLimit(4...10)
                .onChange(of: city.notes) { _, _ in try? context.save() }
        }
        .editorialCard()
    }

    private var favouritePlacesCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(eyebrow: "Keepers", title: "Favourite places")
            if city.favouritePlaces.isEmpty {
                Text("No favourite places saved yet — add the café, viewpoint or street you'd return to.")
                    .foregroundStyle(Palette.mutedInk)
            }
            ForEach(city.favouritePlaces, id: \.self) { place in
                HStack {
                    Label(place, systemImage: "mappin.and.ellipse")
                        .foregroundStyle(Palette.forest)
                    Spacer()
                    Button(role: .destructive) {
                        city.favouritePlaces.removeAll { $0 == place }
                        try? context.save()
                    } label: { Image(systemName: "minus.circle") }
                    .buttonStyle(.plain)
                }
            }
            HStack {
                TextField("Add a favourite place", text: $newPlace)
                    .textFieldStyle(.roundedBorder)
                Button("Add") {
                    let trimmed = newPlace.trimmingCharacters(in: .whitespaces)
                    guard !trimmed.isEmpty else { return }
                    city.favouritePlaces.append(trimmed)
                    newPlace = ""
                    try? context.save()
                }
                .buttonStyle(.borderedProminent).tint(Palette.forest)
                .disabled(newPlace.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .editorialCard()
    }

    private var photoCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(eyebrow: "Photograph", title: "Favourite photo")
            Text(city.photoData == nil
                 ? "Choose a photo from your library to sit alongside the stamp."
                 : "This photo is stored with the city in your passport.")
                .foregroundStyle(Palette.mutedInk)
            HStack(spacing: 12) {
                PhotosPicker(selection: $photoItem, matching: .images) {
                    Label(city.photoData == nil ? "Choose photo" : "Replace photo",
                          systemImage: "photo.on.rectangle")
                }
                .buttonStyle(.borderedProminent).tint(Palette.terracotta)
                if city.photoData != nil {
                    Button(role: .destructive) {
                        city.photoData = nil
                        try? context.save()
                    } label: { Label("Remove", systemImage: "trash") }
                    .buttonStyle(.bordered)
                }
            }
        }
        .editorialCard()
    }

    private var mapCard: some View {
        let coordinate = CLLocationCoordinate2D(latitude: city.latitude, longitude: city.longitude)
        return Map(initialPosition: .region(MKCoordinateRegion(
            center: coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.35, longitudeDelta: 0.35)))) {
            Marker(city.name, coordinate: coordinate).tint(Palette.forest)
        }
        .mapStyle(.standard(elevation: .flat, emphasis: .muted))
        .frame(height: 240)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}
