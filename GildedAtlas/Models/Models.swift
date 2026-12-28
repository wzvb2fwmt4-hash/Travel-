import Foundation
import SwiftData

enum Continent: String, CaseIterable, Codable, Identifiable {
    case europe = "Europe"
    case asia = "Asia"
    case africa = "Africa"
    case northAmerica = "North America"
    case southAmerica = "South America"
    case oceania = "Oceania"
    case antarctica = "Antarctica"
    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .europe: "building.columns"
        case .asia: "torii.gate"
        case .africa: "sun.max"
        case .northAmerica: "mountain.2"
        case .southAmerica: "leaf"
        case .oceania: "water.waves"
        case .antarctica: "snowflake"
        }
    }
}

/// A city in the built-in, searchable catalogue. The catalogue is plain data,
/// so it can grow from the seed list to thousands of entries (or be replaced
/// by a bundled JSON / remote dataset) without touching the UI.
struct CatalogCity: Identifiable, Codable, Hashable {
    let id: String            // stable slug, e.g. "lisbon-pt"
    let name: String
    let country: String
    let countryCode: String   // ISO 3166-1 alpha-2
    let flag: String
    let continent: Continent
    let latitude: Double
    let longitude: Double
    let tagline: String
    let landmark: String
    /// Drives the deterministic, original skyline illustration + stamp colour.
    let artSeed: Int
}

// MARK: - SwiftData models
// Every property has a default and there are no unique constraints, which
// keeps the schema CloudKit-compatible (see PersistenceController).

@Model
final class VisitedCity {
    var id: UUID = UUID()
    var catalogID: String = ""
    var name: String = ""
    var country: String = ""
    var countryCode: String = ""
    var flag: String = "🏳️"
    var continentRaw: String = Continent.europe.rawValue
    var latitude: Double = 0
    var longitude: Double = 0
    var tagline: String = ""
    var landmark: String = ""
    var artSeed: Int = 0
    var dateVisited: Date = Date()
    var visitCount: Int = 1
    var notes: String = ""
    var rating: Int = 0
    var favouritePlaces: [String] = []
    @Attribute(.externalStorage) var photoData: Data?
    var createdAt: Date = Date()

    init(catalog: CatalogCity, dateVisited: Date = Date(), visitCount: Int = 1,
         notes: String = "", rating: Int = 0, favouritePlaces: [String] = []) {
        self.catalogID = catalog.id
        self.name = catalog.name
        self.country = catalog.country
        self.countryCode = catalog.countryCode
        self.flag = catalog.flag
        self.continentRaw = catalog.continent.rawValue
        self.latitude = catalog.latitude
        self.longitude = catalog.longitude
        self.tagline = catalog.tagline
        self.landmark = catalog.landmark
        self.artSeed = catalog.artSeed
        self.dateVisited = dateVisited
        self.visitCount = visitCount
        self.notes = notes
        self.rating = rating
        self.favouritePlaces = favouritePlaces
    }

    init(customName: String, country: String, continent: Continent,
         latitude: Double, longitude: Double, dateVisited: Date = Date()) {
        self.catalogID = "custom-\(UUID().uuidString)"
        self.name = customName
        self.country = country
        self.continentRaw = continent.rawValue
        self.latitude = latitude
        self.longitude = longitude
        self.dateVisited = dateVisited
        self.artSeed = abs(customName.hashValue % 997)
    }

    var continent: Continent { Continent(rawValue: continentRaw) ?? .europe }
}

@Model
final class Trip {
    var id: UUID = UUID()
    var name: String = ""
    var startDate: Date = Date()
    var endDate: Date = Date()
    var notes: String = ""
    var cityNames: [String] = []
    var countryNames: [String] = []
    @Attribute(.externalStorage) var photoData: Data?
    @Relationship(deleteRule: .cascade, inverse: \JournalEntry.trip)
    var entries: [JournalEntry] = []

    init(name: String, startDate: Date, endDate: Date, notes: String = "",
         cityNames: [String] = [], countryNames: [String] = []) {
        self.name = name
        self.startDate = startDate
        self.endDate = endDate
        self.notes = notes
        self.cityNames = cityNames
        self.countryNames = countryNames
    }

    var durationDays: Int {
        max(1, (Calendar.current.dateComponents([.day], from: startDate, to: endDate).day ?? 0) + 1)
    }
}

@Model
final class JournalEntry {
    var id: UUID = UUID()
    var date: Date = Date()
    var title: String = ""
    var body: String = ""
    var placeName: String = ""
    var trip: Trip?

    init(date: Date, title: String, body: String, placeName: String = "") {
        self.date = date
        self.title = title
        self.body = body
        self.placeName = placeName
    }
}

enum WishlistKind: String, CaseIterable, Codable, Identifiable {
    case city = "City"
    case country = "Country"
    case landmark = "Landmark"
    var id: String { rawValue }
}

@Model
final class WishlistItem {
    var id: UUID = UUID()
    var catalogID: String = ""
    var name: String = ""
    var country: String = ""
    var flag: String = "🏳️"
    var continentRaw: String = Continent.europe.rawValue
    var kindRaw: String = WishlistKind.city.rawValue
    var landmark: String = ""
    var notes: String = ""
    var latitude: Double = 0
    var longitude: Double = 0
    var priority: Int = 2          // 1 = someday, 2 = soon, 3 = next
    var isVisited: Bool = false
    var createdAt: Date = Date()

    init(catalog: CatalogCity, kind: WishlistKind = .city, notes: String = "", priority: Int = 2) {
        self.catalogID = catalog.id
        self.name = catalog.name
        self.country = catalog.country
        self.flag = catalog.flag
        self.continentRaw = catalog.continent.rawValue
        self.kindRaw = kind.rawValue
        self.landmark = catalog.landmark
        self.notes = notes
        self.latitude = catalog.latitude
        self.longitude = catalog.longitude
        self.priority = priority
    }

    init(customName: String, country: String, continent: Continent, kind: WishlistKind,
         landmark: String = "", notes: String = "", priority: Int = 2,
         latitude: Double = 0, longitude: Double = 0) {
        self.name = customName
        self.country = country
        self.continentRaw = continent.rawValue
        self.kindRaw = kind.rawValue
        self.landmark = landmark
        self.notes = notes
        self.priority = priority
        self.latitude = latitude
        self.longitude = longitude
    }

    var continent: Continent { Continent(rawValue: continentRaw) ?? .europe }
    var kind: WishlistKind { WishlistKind(rawValue: kindRaw) ?? .city }
}

/// A computed (not stored) achievement.
struct Achievement: Identifiable {
    let id: String
    let title: String
    let detail: String
    let symbol: String
    let isUnlocked: Bool
}
