import Foundation
import SwiftData
import SwiftUI
import UniformTypeIdentifiers

/// JSON export / import of the whole passport. Photos are intentionally
/// excluded (they stay in the local store / photo library) so exports stay
/// small and shareable; everything else round-trips.
struct PassportExport: Codable {
    struct CityDTO: Codable {
        var catalogID: String; var name: String; var country: String
        var countryCode: String; var flag: String; var continent: String
        var latitude: Double; var longitude: Double; var tagline: String
        var landmark: String; var artSeed: Int; var dateVisited: Date
        var visitCount: Int; var notes: String; var rating: Int
        var favouritePlaces: [String]
    }
    struct TripDTO: Codable {
        var name: String; var startDate: Date; var endDate: Date; var notes: String
        var cityNames: [String]; var countryNames: [String]
        var entries: [EntryDTO]
    }
    struct EntryDTO: Codable {
        var date: Date; var title: String; var body: String; var placeName: String
    }
    struct WishlistDTO: Codable {
        var catalogID: String; var name: String; var country: String; var flag: String
        var continent: String; var kind: String; var landmark: String; var notes: String
        var latitude: Double; var longitude: Double; var priority: Int; var isVisited: Bool
    }
    var app: String = "The Gilded Atlas"
    var version: Int = 1
    var exportedAt: Date = Date()
    var cities: [CityDTO] = []
    var trips: [TripDTO] = []
    var wishlist: [WishlistDTO] = []
}

enum PassportTransfer {
    static func makeExport(cities: [VisitedCity], trips: [Trip], wishlist: [WishlistItem]) -> Data {
        let export = PassportExport(
            cities: cities.map {
                .init(catalogID: $0.catalogID, name: $0.name, country: $0.country,
                      countryCode: $0.countryCode, flag: $0.flag, continent: $0.continentRaw,
                      latitude: $0.latitude, longitude: $0.longitude, tagline: $0.tagline,
                      landmark: $0.landmark, artSeed: $0.artSeed, dateVisited: $0.dateVisited,
                      visitCount: $0.visitCount, notes: $0.notes, rating: $0.rating,
                      favouritePlaces: $0.favouritePlaces)
            },
            trips: trips.map { trip in
                .init(name: trip.name, startDate: trip.startDate, endDate: trip.endDate,
                      notes: trip.notes, cityNames: trip.cityNames, countryNames: trip.countryNames,
                      entries: trip.entries.map {
                          .init(date: $0.date, title: $0.title, body: $0.body, placeName: $0.placeName)
                      })
            },
            wishlist: wishlist.map {
                .init(catalogID: $0.catalogID, name: $0.name, country: $0.country, flag: $0.flag,
                      continent: $0.continentRaw, kind: $0.kindRaw, landmark: $0.landmark,
                      notes: $0.notes, latitude: $0.latitude, longitude: $0.longitude,
                      priority: $0.priority, isVisited: $0.isVisited)
            }
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return (try? encoder.encode(export)) ?? Data()
    }

    /// Imports, skipping cities/wishlist items that already exist
    /// (matched by name + country) so re-importing is safe.
    @MainActor
    static func importData(_ data: Data, context: ModelContext,
                           existingCities: [VisitedCity],
                           existingWishlist: [WishlistItem]) throws -> String {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let payload = try decoder.decode(PassportExport.self, from: data)

        var addedCities = 0, addedTrips = 0, addedWishlist = 0
        let cityKeys = Set(existingCities.map { "\($0.name.lowercased())|\($0.country.lowercased())" })
        for dto in payload.cities where !cityKeys.contains("\(dto.name.lowercased())|\(dto.country.lowercased())") {
            let continent = Continent(rawValue: dto.continent) ?? .europe
            let city = VisitedCity(customName: dto.name, country: dto.country, continent: continent,
                                   latitude: dto.latitude, longitude: dto.longitude,
                                   dateVisited: dto.dateVisited)
            city.catalogID = dto.catalogID; city.countryCode = dto.countryCode
            city.flag = dto.flag; city.tagline = dto.tagline; city.landmark = dto.landmark
            city.artSeed = dto.artSeed; city.visitCount = dto.visitCount
            city.notes = dto.notes; city.rating = dto.rating
            city.favouritePlaces = dto.favouritePlaces
            context.insert(city); addedCities += 1
        }
        for dto in payload.trips {
            let trip = Trip(name: dto.name, startDate: dto.startDate, endDate: dto.endDate,
                            notes: dto.notes, cityNames: dto.cityNames, countryNames: dto.countryNames)
            context.insert(trip)
            for entryDTO in dto.entries {
                let entry = JournalEntry(date: entryDTO.date, title: entryDTO.title,
                                         body: entryDTO.body, placeName: entryDTO.placeName)
                entry.trip = trip
                context.insert(entry)
            }
            addedTrips += 1
        }
        let wishKeys = Set(existingWishlist.map { "\($0.name.lowercased())|\($0.country.lowercased())" })
        for dto in payload.wishlist where !wishKeys.contains("\(dto.name.lowercased())|\(dto.country.lowercased())") {
            let item = WishlistItem(customName: dto.name, country: dto.country,
                                    continent: Continent(rawValue: dto.continent) ?? .europe,
                                    kind: WishlistKind(rawValue: dto.kind) ?? .city,
                                    landmark: dto.landmark, notes: dto.notes, priority: dto.priority,
                                    latitude: dto.latitude, longitude: dto.longitude)
            item.catalogID = dto.catalogID; item.flag = dto.flag; item.isVisited = dto.isVisited
            context.insert(item); addedWishlist += 1
        }
        try context.save()
        return "Imported \(addedCities) cities, \(addedTrips) trips and \(addedWishlist) wishlist places."
    }
}

/// FileDocument wrapper so `.fileExporter` can save the JSON.
struct JSONDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var data: Data
    init(data: Data) { self.data = data }
    init(configuration: ReadConfiguration) throws {
        data = configuration.file.regularFileContents ?? Data()
    }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
