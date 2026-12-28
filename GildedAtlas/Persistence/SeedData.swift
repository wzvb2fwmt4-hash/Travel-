import Foundation
import SwiftData

/// Realistic sample data, inserted once on first launch (only when the
/// store is completely empty, so it never overwrites Angelo's own data).
enum SeedData {
    @MainActor
    static func seedIfNeeded(context: ModelContext) {
        let existing = (try? context.fetchCount(FetchDescriptor<VisitedCity>())) ?? 0
        guard existing == 0 else { return }

        func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
            Calendar.current.date(from: DateComponents(year: year, month: month, day: day)) ?? Date()
        }
        func catalog(_ id: String) -> CatalogCity {
            CityCatalog.city(id: id) ?? CityCatalog.all[0]
        }

        let visited: [VisitedCity] = [
            VisitedCity(catalog: catalog("lisbon-pt"), dateVisited: date(2024, 5, 12), visitCount: 2,
                        notes: "Golden hour over the Tagus, custard tarts still warm from the oven. The tram bells at dawn are now a core memory.",
                        rating: 5, favouritePlaces: ["Alfama at sunrise", "Pastéis de Belém", "Miradouro da Senhora do Monte"]),
            VisitedCity(catalog: catalog("porto-pt"), dateVisited: date(2024, 5, 17), visitCount: 1,
                        notes: "Cellar tour across the river, then grilled sardines as the lights came on.",
                        rating: 4, favouritePlaces: ["Ribeira waterfront", "Livraria Lello"]),
            VisitedCity(catalog: catalog("paris-fr"), dateVisited: date(2023, 10, 3), visitCount: 3,
                        notes: "Third visit and still finding new passages couverts. Rainy morning at the Musée de l'Orangerie.",
                        rating: 5, favouritePlaces: ["Jardin du Luxembourg", "Le Marais", "Sainte-Chapelle"]),
            VisitedCity(catalog: catalog("rome-it"), dateVisited: date(2023, 4, 21), visitCount: 2,
                        notes: "Espresso standing at the counter, then the Forum before the crowds.",
                        rating: 5, favouritePlaces: ["Trastevere evenings", "Pantheon at opening time"]),
            VisitedCity(catalog: catalog("venice-it"), dateVisited: date(2023, 4, 26), visitCount: 1,
                        notes: "Got happily lost twice. Worth every wrong turn.",
                        rating: 4, favouritePlaces: ["Dorsoduro", "Libreria Acqua Alta"]),
            VisitedCity(catalog: catalog("barcelona-es"), dateVisited: date(2022, 9, 8), visitCount: 2,
                        notes: "Gaudí in the morning, vermouth at noon, sea by evening.",
                        rating: 5, favouritePlaces: ["Gràcia", "Palau de la Música"]),
            VisitedCity(catalog: catalog("berlin-de"), dateVisited: date(2024, 11, 9), visitCount: 4,
                        notes: "Home turf energy — galleries, lakes in summer, the best bakery queue in Neukölln.",
                        rating: 5, favouritePlaces: ["Tempelhofer Feld", "Museum Island"]),
            VisitedCity(catalog: catalog("vienna-at"), dateVisited: date(2024, 12, 14), visitCount: 1,
                        notes: "Christmas markets and a concert in a candlelit hall.",
                        rating: 4, favouritePlaces: ["Café Central", "Belvedere gardens"]),
            VisitedCity(catalog: catalog("kyoto-jp"), dateVisited: date(2025, 3, 28), visitCount: 1,
                        notes: "Cherry blossom along the Philosopher's Path. Quietest city mornings I've known.",
                        rating: 5, favouritePlaces: ["Arashiyama bamboo grove", "Nishiki Market"]),
            VisitedCity(catalog: catalog("tokyo-jp"), dateVisited: date(2025, 4, 2), visitCount: 1,
                        notes: "Shrine gardens hidden between towers; ramen at midnight in Shimokitazawa.",
                        rating: 5, favouritePlaces: ["Yanaka", "Shimokitazawa"]),
            VisitedCity(catalog: catalog("marrakech-ma"), dateVisited: date(2022, 2, 18), visitCount: 1,
                        notes: "Mint tea on a rooftop as the call to prayer rolled over the medina.",
                        rating: 4, favouritePlaces: ["Jardin Majorelle", "Bahia Palace"]),
            VisitedCity(catalog: catalog("new-york-us"), dateVisited: date(2019, 6, 15), visitCount: 2,
                        notes: "First solo trip. Skyline from the ferry never gets old.",
                        rating: 4, favouritePlaces: ["The High Line", "Brooklyn Heights Promenade"]),
        ]
        visited.forEach { context.insert($0) }

        let iberia = Trip(name: "Iberian Spring", startDate: date(2024, 5, 10), endDate: date(2024, 5, 20),
                          notes: "Slow trains, long lunches, Atlantic light.",
                          cityNames: ["Lisbon", "Porto"], countryNames: ["Portugal"])
        let italy = Trip(name: "Italian Chapters", startDate: date(2023, 4, 20), endDate: date(2023, 4, 30),
                         notes: "Rome to Venice by rail.",
                         cityNames: ["Rome", "Venice"], countryNames: ["Italy"])
        let japan = Trip(name: "Sakura Season", startDate: date(2025, 3, 26), endDate: date(2025, 4, 6),
                         notes: "Blossom-chasing from Kyoto to Tokyo.",
                         cityNames: ["Kyoto", "Tokyo"], countryNames: ["Japan"])
        let paris = Trip(name: "A Parisian Long Weekend", startDate: date(2023, 10, 3), endDate: date(2023, 10, 7),
                         notes: "Museums, markets and one perfect croissant hunt.",
                         cityNames: ["Paris"], countryNames: ["France"])
        [iberia, italy, japan, paris].forEach { context.insert($0) }

        let entries: [(Trip, JournalEntry)] = [
            (iberia, JournalEntry(date: date(2024, 5, 12), title: "Alfama at dawn",
                                  body: "Climbed to the miradouro before the city woke. Bells, swallows, and the river turning gold.",
                                  placeName: "Lisbon")),
            (iberia, JournalEntry(date: date(2024, 5, 17), title: "Across the Douro",
                                  body: "Port tasting in Gaia, then the cable car back over the rooftops at dusk.",
                                  placeName: "Porto")),
            (italy, JournalEntry(date: date(2023, 4, 21), title: "Rome before crowds",
                                 body: "Forum at opening time — just pigeons, pine trees and two thousand years.",
                                 placeName: "Rome")),
            (japan, JournalEntry(date: date(2025, 3, 28), title: "Blossom report: perfect",
                                 body: "Full bloom along the canal. Bought a picnic from the market and ate under the trees like everyone else.",
                                 placeName: "Kyoto")),
            (japan, JournalEntry(date: date(2025, 4, 2), title: "Tokyo, gently",
                                 body: "Yanaka's old streets in the morning, vinyl bars at night. The city contains multitudes.",
                                 placeName: "Tokyo")),
        ]
        for (trip, entry) in entries {
            entry.trip = trip
            context.insert(entry)
        }

        let wishlist: [WishlistItem] = [
            WishlistItem(catalog: catalog("reykjavik-is"), notes: "Northern lights + a geothermal lagoon.", priority: 3),
            WishlistItem(catalog: catalog("athens-gr"), notes: "Acropolis at opening, then island-hop.", priority: 2),
            WishlistItem(catalog: catalog("cusco-pe"), notes: "Slow acclimatisation, then Machu Picchu.", priority: 3),
            WishlistItem(catalog: catalog("cape-town-za"), notes: "Table Mountain hike and the peninsula drive.", priority: 2),
            WishlistItem(catalog: catalog("queenstown-nz"), notes: "Lake Wakatipu in autumn colours.", priority: 1),
            WishlistItem(catalog: catalog("hanoi-vn"), notes: "Old Quarter food crawl, Ha Long Bay overnight.", priority: 2),
            WishlistItem(catalog: catalog("santorini-gr"), kind: .landmark, notes: "Oia at sunset — go in shoulder season.", priority: 1),
            WishlistItem(catalog: catalog("tbilisi-ge"), notes: "Wine, baths and balcony architecture.", priority: 2),
        ]
        wishlist.forEach { context.insert($0) }

        try? context.save()
    }
}
