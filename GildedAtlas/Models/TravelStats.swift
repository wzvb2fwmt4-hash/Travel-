import Foundation

/// Pure, testable statistics derived from the stored collection.
struct TravelStats {
    let cities: [VisitedCity]
    let trips: [Trip]
    let wishlist: [WishlistItem]

    /// UN member states + observers, the usual "countries in the world" figure.
    static let totalCountriesInWorld = 195

    var countryCount: Int { Set(cities.map(\.country)).count }
    var cityCount: Int { cities.count }
    var continentCount: Int { Set(cities.map(\.continentRaw)).count }
    var tripCount: Int { trips.count }
    var totalVisits: Int { cities.reduce(0) { $0 + $1.visitCount } }
    var worldPercent: Double {
        guard Self.totalCountriesInWorld > 0 else { return 0 }
        return Double(countryCount) / Double(Self.totalCountriesInWorld) * 100
    }
    var worldPercentText: String { String(format: "%.1f%%", worldPercent) }

    var countries: [String] { Array(Set(cities.map(\.country))).sorted() }

    func cities(inCountry country: String) -> [VisitedCity] {
        cities.filter { $0.country == country }.sorted { $0.dateVisited < $1.dateVisited }
    }

    var mostVisitedCity: VisitedCity? { cities.max { $0.visitCount < $1.visitCount } }

    var mostVisitedCountry: (name: String, visits: Int)? {
        let grouped = Dictionary(grouping: cities, by: \.country)
        return grouped
            .map { (name: $0.key, visits: $0.value.reduce(0) { $0 + $1.visitCount }) }
            .max { $0.visits < $1.visits }
    }

    /// Countries visited per continent, in a stable editorial order.
    var countriesPerContinent: [(continent: Continent, count: Int)] {
        Continent.allCases.compactMap { continent in
            let count = Set(cities.filter { $0.continent == continent }.map(\.country)).count
            return count > 0 ? (continent, count) : nil
        }
    }

    /// Cities first visited per year, ascending.
    var citiesPerYear: [(year: Int, count: Int)] {
        let grouped = Dictionary(grouping: cities) { $0.dateVisited.year }
        return grouped.map { (year: $0.key, count: $0.value.count) }.sorted { $0.year < $1.year }
    }

    var achievements: [Achievement] {
        let continents = continentCount
        func badge(_ id: String, _ title: String, _ detail: String, _ symbol: String, _ unlocked: Bool) -> Achievement {
            Achievement(id: id, title: title, detail: detail, symbol: symbol, isUnlocked: unlocked)
        }
        var list: [Achievement] = [
            badge("first-stamp", "First Stamp", "Collect your first city", "seal", cityCount >= 1),
            badge("ten-cities", "Ten Cities", "Collect 10 cities", "building.2", cityCount >= 10),
            badge("fifty-cities", "Fifty Cities", "Collect 50 cities", "building.columns", cityCount >= 50),
            badge("five-countries", "Five Countries", "Visit 5 countries", "flag", countryCount >= 5),
            badge("twenty-countries", "Twenty Countries", "Visit 20 countries", "globe.europe.africa", countryCount >= 20),
            badge("three-continents", "Three Continents", "Explore 3 continents", "globe", continents >= 3),
            badge("all-continents", "Every Continent", "Explore all 7 continents", "globe.americas", continents >= 7),
            badge("returning", "Familiar Streets", "Visit one city 3+ times", "arrow.triangle.2.circlepath",
                  cities.contains { $0.visitCount >= 3 }),
            badge("journal-keeper", "Journal Keeper", "Record 5 trips", "book.closed", tripCount >= 5),
            badge("dreamer", "The Dreamer", "Save 10 wishlist places", "sparkles", wishlist.count >= 10),
        ]
        for continent in Continent.allCases where continent != .antarctica {
            let unlocked = cities.contains { $0.continent == continent }
            list.append(badge("continent-\(continent.rawValue)", "\(continent.rawValue) Badge",
                              "Collect a city in \(continent.rawValue)", continent.symbol, unlocked))
        }
        return list
    }
}
