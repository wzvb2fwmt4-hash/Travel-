import SwiftUI
import SwiftData
import MapKit

struct ExploreView: View {
    @Query(sort: \VisitedCity.dateVisited, order: .reverse) private var cities: [VisitedCity]
    @Query private var trips: [Trip]
    @Query private var wishlist: [WishlistItem]
    @State private var showingAddCity = false
    @State private var showWishlistOnMap = true
    @State private var camera: MapCameraPosition = .region(
        MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: 28, longitude: 12),
                           span: MKCoordinateSpan(latitudeDelta: 85, longitudeDelta: 120)))

    private var stats: TravelStats { TravelStats(cities: cities, trips: trips, wishlist: wishlist) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    mapCard
                    statsCard
                    recentStamps
                }
                .padding(20)
                .frame(maxWidth: 900)
                .frame(maxWidth: .infinity)
            }
            .paperBackground()
            .navigationTitle("Explore")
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
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Eyebrow(text: "The Gilded Atlas · Personal passport")
            Text("Your world,\nbeautifully collected.")
                .font(AppFont.display(38))
                .foregroundStyle(Palette.forest)
                .lineSpacing(2)
            Text("Every stamp is a story. \(stats.worldPercentText) of the world's countries are already yours.")
                .font(AppFont.body(16)).foregroundStyle(Palette.mutedInk)
        }
    }

    private var mapCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Map(position: $camera) {
                ForEach(cities) { city in
                    Marker(city.name,
                           coordinate: CLLocationCoordinate2D(latitude: city.latitude, longitude: city.longitude))
                        .tint(Palette.forest)
                }
                if showWishlistOnMap {
                    ForEach(wishlist.filter { !$0.isVisited && ($0.latitude != 0 || $0.longitude != 0) }) { item in
                        Marker(item.name, systemImage: "sparkles",
                               coordinate: CLLocationCoordinate2D(latitude: item.latitude, longitude: item.longitude))
                            .tint(Palette.terracotta)
                    }
                }
            }
            .mapStyle(.standard(elevation: .flat, emphasis: .muted, pointsOfInterest: .excludingAll))
            .frame(height: 340)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Palette.forest.opacity(0.12), lineWidth: 1))

            HStack {
                Label("Visited", systemImage: "mappin.circle.fill").foregroundStyle(Palette.forest)
                Label("Wishlist", systemImage: "sparkles").foregroundStyle(Palette.terracotta)
                Spacer()
                Toggle("Show wishlist", isOn: $showWishlistOnMap)
                    .labelsHidden()
                    .tint(Palette.terracotta)
            }
            .font(AppFont.body(13, weight: .medium))

            HStack(spacing: 10) {
                Button("World") {
                    withAnimation {
                        camera = .region(MKCoordinateRegion(
                            center: CLLocationCoordinate2D(latitude: 28, longitude: 12),
                            span: MKCoordinateSpan(latitudeDelta: 85, longitudeDelta: 120)))
                    }
                }
                Button("Europe") {
                    withAnimation {
                        camera = .region(MKCoordinateRegion(
                            center: CLLocationCoordinate2D(latitude: 49, longitude: 12),
                            span: MKCoordinateSpan(latitudeDelta: 28, longitudeDelta: 38)))
                    }
                }
                Button("Asia-Pacific") {
                    withAnimation {
                        camera = .region(MKCoordinateRegion(
                            center: CLLocationCoordinate2D(latitude: 22, longitude: 118),
                            span: MKCoordinateSpan(latitudeDelta: 55, longitudeDelta: 80)))
                    }
                }
                Button("Americas") {
                    withAnimation {
                        camera = .region(MKCoordinateRegion(
                            center: CLLocationCoordinate2D(latitude: 8, longitude: -82),
                            span: MKCoordinateSpan(latitudeDelta: 75, longitudeDelta: 90)))
                    }
                }
            }
            .buttonStyle(.bordered)
            .tint(Palette.forest)
            .font(AppFont.body(13, weight: .semibold))
        }
        .editorialCard()
    }

    private var statsCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            SectionHeader(eyebrow: "Travel ledger", title: "So far, so wandered")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 16)], spacing: 18) {
                StatBlock(value: "\(stats.countryCount)", label: "Countries")
                StatBlock(value: "\(stats.cityCount)", label: "Cities")
                StatBlock(value: "\(stats.continentCount) / 7", label: "Continents")
                StatBlock(value: "\(stats.tripCount)", label: "Trips")
                StatBlock(value: stats.worldPercentText, label: "World explored")
            }
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Passport progress").font(AppFont.body(14, weight: .semibold))
                        .foregroundStyle(Palette.forest)
                    Spacer()
                    Text("\(stats.countryCount) of \(TravelStats.totalCountriesInWorld) countries")
                        .font(AppFont.body(13)).foregroundStyle(Palette.mutedInk)
                }
                ProgressView(value: Double(stats.countryCount),
                             total: Double(TravelStats.totalCountriesInWorld))
                    .tint(Palette.terracotta)
                    .scaleEffect(y: 1.6)
            }
        }
        .editorialCard()
    }

    private var recentStamps: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(eyebrow: "Latest ink", title: "Recent stamps")
            if cities.isEmpty {
                EmptyStateView(symbol: "seal", title: "No stamps yet",
                               message: "Tap + to collect the first city in your passport.")
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(cities.prefix(10)) { city in
                            NavigationLink {
                                CityDetailView(city: city)
                            } label: {
                                VStack(spacing: 8) {
                                    StampView(title: city.name, subtitle: city.country,
                                              date: city.dateVisited, seed: city.artSeed, size: 104)
                                    Text(city.name).font(AppFont.display(16))
                                        .foregroundStyle(Palette.forest)
                                }
                                .padding(14)
                                .background(Palette.paper, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }
}
