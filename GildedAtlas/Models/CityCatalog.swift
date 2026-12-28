import Foundation

/// Built-in searchable catalogue (74 seed cities).
/// Add entries here — or swap this array for a bundled JSON decode — to scale
/// to thousands of cities without changing any view code.
enum CityCatalog {
    static let all: [CatalogCity] = [
        CatalogCity(id: "lisbon-pt", name: "Lisbon", country: "Portugal", countryCode: "PT", flag: "🇵🇹", continent: .europe, latitude: 38.7223, longitude: -9.1393, tagline: "Trams, tiles and Atlantic light", landmark: "Belém Tower", artSeed: 11),
        CatalogCity(id: "porto-pt", name: "Porto", country: "Portugal", countryCode: "PT", flag: "🇵🇹", continent: .europe, latitude: 41.1579, longitude: -8.6291, tagline: "Riverfront port wine cellars", landmark: "Dom Luís I Bridge", artSeed: 48),
        CatalogCity(id: "paris-fr", name: "Paris", country: "France", countryCode: "FR", flag: "🇫🇷", continent: .europe, latitude: 48.8566, longitude: 2.3522, tagline: "Boulevards and café mornings", landmark: "Eiffel Tower", artSeed: 85),
        CatalogCity(id: "lyon-fr", name: "Lyon", country: "France", countryCode: "FR", flag: "🇫🇷", continent: .europe, latitude: 45.764, longitude: 4.8357, tagline: "France's gastronomic heart", landmark: "Basilica of Notre-Dame de Fourvière", artSeed: 122),
        CatalogCity(id: "rome-it", name: "Rome", country: "Italy", countryCode: "IT", flag: "🇮🇹", continent: .europe, latitude: 41.9028, longitude: 12.4964, tagline: "Layers of empire and espresso", landmark: "Colosseum", artSeed: 159),
        CatalogCity(id: "venice-it", name: "Venice", country: "Italy", countryCode: "IT", flag: "🇮🇹", continent: .europe, latitude: 45.4408, longitude: 12.3155, tagline: "A city afloat on lagoon light", landmark: "St Mark's Basilica", artSeed: 196),
        CatalogCity(id: "florence-it", name: "Florence", country: "Italy", countryCode: "IT", flag: "🇮🇹", continent: .europe, latitude: 43.7696, longitude: 11.2558, tagline: "Renaissance art at every corner", landmark: "Florence Cathedral", artSeed: 233),
        CatalogCity(id: "barcelona-es", name: "Barcelona", country: "Spain", countryCode: "ES", flag: "🇪🇸", continent: .europe, latitude: 41.3874, longitude: 2.1686, tagline: "Modernista curves by the sea", landmark: "Sagrada Família", artSeed: 270),
        CatalogCity(id: "madrid-es", name: "Madrid", country: "Spain", countryCode: "ES", flag: "🇪🇸", continent: .europe, latitude: 40.4168, longitude: -3.7038, tagline: "Grand avenues, late dinners", landmark: "Prado Museum", artSeed: 307),
        CatalogCity(id: "seville-es", name: "Seville", country: "Spain", countryCode: "ES", flag: "🇪🇸", continent: .europe, latitude: 37.3891, longitude: -5.9845, tagline: "Orange trees and flamenco nights", landmark: "Real Alcázar", artSeed: 344),
        CatalogCity(id: "berlin-de", name: "Berlin", country: "Germany", countryCode: "DE", flag: "🇩🇪", continent: .europe, latitude: 52.52, longitude: 13.405, tagline: "History, art and reinvention", landmark: "Brandenburg Gate", artSeed: 381),
        CatalogCity(id: "munich-de", name: "Munich", country: "Germany", countryCode: "DE", flag: "🇩🇪", continent: .europe, latitude: 48.1351, longitude: 11.582, tagline: "Beer gardens and Alpine gateways", landmark: "Marienplatz", artSeed: 418),
        CatalogCity(id: "vienna-at", name: "Vienna", country: "Austria", countryCode: "AT", flag: "🇦🇹", continent: .europe, latitude: 48.2082, longitude: 16.3738, tagline: "Imperial palaces and coffee houses", landmark: "Schönbrunn Palace", artSeed: 455),
        CatalogCity(id: "prague-cz", name: "Prague", country: "Czechia", countryCode: "CZ", flag: "🇨🇿", continent: .europe, latitude: 50.0755, longitude: 14.4378, tagline: "A fairytale of spires", landmark: "Charles Bridge", artSeed: 492),
        CatalogCity(id: "budapest-hu", name: "Budapest", country: "Hungary", countryCode: "HU", flag: "🇭🇺", continent: .europe, latitude: 47.4979, longitude: 19.0402, tagline: "Thermal baths on the Danube", landmark: "Parliament Building", artSeed: 529),
        CatalogCity(id: "amsterdam-nl", name: "Amsterdam", country: "Netherlands", countryCode: "NL", flag: "🇳🇱", continent: .europe, latitude: 52.3676, longitude: 4.9041, tagline: "Canals, bicycles and gabled houses", landmark: "Rijksmuseum", artSeed: 566),
        CatalogCity(id: "brussels-be", name: "Brussels", country: "Belgium", countryCode: "BE", flag: "🇧🇪", continent: .europe, latitude: 50.8503, longitude: 4.3517, tagline: "Grand squares and chocolate", landmark: "Grand Place", artSeed: 603),
        CatalogCity(id: "london-gb", name: "London", country: "United Kingdom", countryCode: "GB", flag: "🇬🇧", continent: .europe, latitude: 51.5074, longitude: -0.1278, tagline: "A world city on the Thames", landmark: "Tower Bridge", artSeed: 640),
        CatalogCity(id: "edinburgh-gb", name: "Edinburgh", country: "United Kingdom", countryCode: "GB", flag: "🇬🇧", continent: .europe, latitude: 55.9533, longitude: -3.1883, tagline: "Castle rock and festival streets", landmark: "Edinburgh Castle", artSeed: 677),
        CatalogCity(id: "dublin-ie", name: "Dublin", country: "Ireland", countryCode: "IE", flag: "🇮🇪", continent: .europe, latitude: 53.3498, longitude: -6.2603, tagline: "Literary pubs and Georgian squares", landmark: "Trinity College", artSeed: 714),
        CatalogCity(id: "reykjavik-is", name: "Reykjavík", country: "Iceland", countryCode: "IS", flag: "🇮🇸", continent: .europe, latitude: 64.1466, longitude: -21.9426, tagline: "Northern lights and geothermal lagoons", landmark: "Hallgrímskirkja", artSeed: 751),
        CatalogCity(id: "copenhagen-dk", name: "Copenhagen", country: "Denmark", countryCode: "DK", flag: "🇩🇰", continent: .europe, latitude: 55.6761, longitude: 12.5683, tagline: "Hygge harbours and design", landmark: "Nyhavn", artSeed: 788),
        CatalogCity(id: "stockholm-se", name: "Stockholm", country: "Sweden", countryCode: "SE", flag: "🇸🇪", continent: .europe, latitude: 59.3293, longitude: 18.0686, tagline: "An archipelago capital", landmark: "Gamla Stan", artSeed: 825),
        CatalogCity(id: "oslo-no", name: "Oslo", country: "Norway", countryCode: "NO", flag: "🇳🇴", continent: .europe, latitude: 59.9139, longitude: 10.7522, tagline: "Fjord-side Nordic calm", landmark: "Oslo Opera House", artSeed: 862),
        CatalogCity(id: "helsinki-fi", name: "Helsinki", country: "Finland", countryCode: "FI", flag: "🇫🇮", continent: .europe, latitude: 60.1699, longitude: 24.9384, tagline: "Saunas and Baltic design", landmark: "Helsinki Cathedral", artSeed: 899),
        CatalogCity(id: "athens-gr", name: "Athens", country: "Greece", countryCode: "GR", flag: "🇬🇷", continent: .europe, latitude: 37.9838, longitude: 23.7275, tagline: "Ancient marble, modern energy", landmark: "Acropolis", artSeed: 936),
        CatalogCity(id: "santorini-gr", name: "Santorini", country: "Greece", countryCode: "GR", flag: "🇬🇷", continent: .europe, latitude: 36.3932, longitude: 25.4615, tagline: "White villages over a caldera", landmark: "Oia", artSeed: 973),
        CatalogCity(id: "dubrovnik-hr", name: "Dubrovnik", country: "Croatia", countryCode: "HR", flag: "🇭🇷", continent: .europe, latitude: 42.6507, longitude: 18.0944, tagline: "Walled old town on the Adriatic", landmark: "City Walls", artSeed: 1010),
        CatalogCity(id: "warsaw-pl", name: "Warsaw", country: "Poland", countryCode: "PL", flag: "🇵🇱", continent: .europe, latitude: 52.2297, longitude: 21.0122, tagline: "Rebuilt with pride", landmark: "Old Town Market Square", artSeed: 1047),
        CatalogCity(id: "krakow-pl", name: "Kraków", country: "Poland", countryCode: "PL", flag: "🇵🇱", continent: .europe, latitude: 50.0647, longitude: 19.945, tagline: "Medieval square, timeless charm", landmark: "Wawel Castle", artSeed: 1084),
        CatalogCity(id: "istanbul-tr", name: "Istanbul", country: "Türkiye", countryCode: "TR", flag: "🇹🇷", continent: .asia, latitude: 41.0082, longitude: 28.9784, tagline: "Where continents meet", landmark: "Hagia Sophia", artSeed: 1121),
        CatalogCity(id: "kyoto-jp", name: "Kyoto", country: "Japan", countryCode: "JP", flag: "🇯🇵", continent: .asia, latitude: 35.0116, longitude: 135.7681, tagline: "Temples, gardens and quiet lanes", landmark: "Fushimi Inari Shrine", artSeed: 1158),
        CatalogCity(id: "tokyo-jp", name: "Tokyo", country: "Japan", countryCode: "JP", flag: "🇯🇵", continent: .asia, latitude: 35.6762, longitude: 139.6503, tagline: "Neon districts and shrine gardens", landmark: "Sensō-ji", artSeed: 1195),
        CatalogCity(id: "osaka-jp", name: "Osaka", country: "Japan", countryCode: "JP", flag: "🇯🇵", continent: .asia, latitude: 34.6937, longitude: 135.5023, tagline: "Japan's kitchen, castle views", landmark: "Osaka Castle", artSeed: 1232),
        CatalogCity(id: "seoul-kr", name: "Seoul", country: "South Korea", countryCode: "KR", flag: "🇰🇷", continent: .asia, latitude: 37.5665, longitude: 126.978, tagline: "Palaces amid a digital metropolis", landmark: "Gyeongbokgung Palace", artSeed: 1269),
        CatalogCity(id: "bangkok-th", name: "Bangkok", country: "Thailand", countryCode: "TH", flag: "🇹🇭", continent: .asia, latitude: 13.7563, longitude: 100.5018, tagline: "Temples, canals and street food", landmark: "Grand Palace", artSeed: 1306),
        CatalogCity(id: "chiang-mai-th", name: "Chiang Mai", country: "Thailand", countryCode: "TH", flag: "🇹🇭", continent: .asia, latitude: 18.7883, longitude: 98.9853, tagline: "Mountain temples and night markets", landmark: "Wat Phra That Doi Suthep", artSeed: 1343),
        CatalogCity(id: "hanoi-vn", name: "Hanoi", country: "Vietnam", countryCode: "VN", flag: "🇻🇳", continent: .asia, latitude: 21.0278, longitude: 105.8342, tagline: "Old Quarter lakes and phở", landmark: "Hoàn Kiếm Lake", artSeed: 1380),
        CatalogCity(id: "singapore-sg", name: "Singapore", country: "Singapore", countryCode: "SG", flag: "🇸🇬", continent: .asia, latitude: 1.3521, longitude: 103.8198, tagline: "A garden city of the future", landmark: "Marina Bay Sands", artSeed: 1417),
        CatalogCity(id: "kuala-lumpur-my", name: "Kuala Lumpur", country: "Malaysia", countryCode: "MY", flag: "🇲🇾", continent: .asia, latitude: 3.139, longitude: 101.6869, tagline: "Twin towers over tropical streets", landmark: "Petronas Towers", artSeed: 1454),
        CatalogCity(id: "bali-id", name: "Bali", country: "Indonesia", countryCode: "ID", flag: "🇮🇩", continent: .asia, latitude: -8.4095, longitude: 115.1889, tagline: "Island of temples and rice terraces", landmark: "Tanah Lot", artSeed: 1491),
        CatalogCity(id: "mumbai-in", name: "Mumbai", country: "India", countryCode: "IN", flag: "🇮🇳", continent: .asia, latitude: 19.076, longitude: 72.8777, tagline: "Bollywood energy on the Arabian Sea", landmark: "Gateway of India", artSeed: 1528),
        CatalogCity(id: "jaipur-in", name: "Jaipur", country: "India", countryCode: "IN", flag: "🇮🇳", continent: .asia, latitude: 26.9124, longitude: 75.7873, tagline: "The Pink City's palaces", landmark: "Hawa Mahal", artSeed: 1565),
        CatalogCity(id: "kathmandu-np", name: "Kathmandu", country: "Nepal", countryCode: "NP", flag: "🇳🇵", continent: .asia, latitude: 27.7103, longitude: 85.3222, tagline: "Gateway to the Himalayas", landmark: "Boudhanath Stupa", artSeed: 1602),
        CatalogCity(id: "dubai-ae", name: "Dubai", country: "United Arab Emirates", countryCode: "AE", flag: "🇦🇪", continent: .asia, latitude: 25.2048, longitude: 55.2708, tagline: "Desert futurism", landmark: "Burj Khalifa", artSeed: 1639),
        CatalogCity(id: "jerusalem-il", name: "Jerusalem", country: "Israel", countryCode: "IL", flag: "🇮🇱", continent: .asia, latitude: 31.7683, longitude: 35.2137, tagline: "Ancient stones, layered faiths", landmark: "Old City", artSeed: 1676),
        CatalogCity(id: "tbilisi-ge", name: "Tbilisi", country: "Georgia", countryCode: "GE", flag: "🇬🇪", continent: .asia, latitude: 41.7151, longitude: 44.8271, tagline: "Balconies, baths and wine", landmark: "Narikala Fortress", artSeed: 1713),
        CatalogCity(id: "marrakech-ma", name: "Marrakech", country: "Morocco", countryCode: "MA", flag: "🇲🇦", continent: .africa, latitude: 31.6295, longitude: -7.9811, tagline: "Medina colours and Atlas views", landmark: "Jemaa el-Fnaa", artSeed: 1750),
        CatalogCity(id: "cairo-eg", name: "Cairo", country: "Egypt", countryCode: "EG", flag: "🇪🇬", continent: .africa, latitude: 30.0444, longitude: 31.2357, tagline: "Pyramids on the horizon", landmark: "Pyramids of Giza", artSeed: 1787),
        CatalogCity(id: "cape-town-za", name: "Cape Town", country: "South Africa", countryCode: "ZA", flag: "🇿🇦", continent: .africa, latitude: -33.9249, longitude: 18.4241, tagline: "Table Mountain meets two oceans", landmark: "Table Mountain", artSeed: 1824),
        CatalogCity(id: "nairobi-ke", name: "Nairobi", country: "Kenya", countryCode: "KE", flag: "🇰🇪", continent: .africa, latitude: -1.2921, longitude: 36.8219, tagline: "Safari capital", landmark: "Nairobi National Park", artSeed: 1861),
        CatalogCity(id: "zanzibar-city-tz", name: "Zanzibar City", country: "Tanzania", countryCode: "TZ", flag: "🇹🇿", continent: .africa, latitude: -6.1659, longitude: 39.2026, tagline: "Spice island stone town", landmark: "Stone Town", artSeed: 1898),
        CatalogCity(id: "accra-gh", name: "Accra", country: "Ghana", countryCode: "GH", flag: "🇬🇭", continent: .africa, latitude: 5.6037, longitude: -0.187, tagline: "Atlantic energy and highlife", landmark: "Kwame Nkrumah Mausoleum", artSeed: 1935),
        CatalogCity(id: "new-york-us", name: "New York", country: "United States", countryCode: "US", flag: "🇺🇸", continent: .northAmerica, latitude: 40.7128, longitude: -74.006, tagline: "The city that never sleeps", landmark: "Statue of Liberty", artSeed: 1972),
        CatalogCity(id: "san-francisco-us", name: "San Francisco", country: "United States", countryCode: "US", flag: "🇺🇸", continent: .northAmerica, latitude: 37.7749, longitude: -122.4194, tagline: "Fog, hills and a golden bridge", landmark: "Golden Gate Bridge", artSeed: 2009),
        CatalogCity(id: "chicago-us", name: "Chicago", country: "United States", countryCode: "US", flag: "🇺🇸", continent: .northAmerica, latitude: 41.8781, longitude: -87.6298, tagline: "Architecture on the lake", landmark: "Millennium Park", artSeed: 2046),
        CatalogCity(id: "new-orleans-us", name: "New Orleans", country: "United States", countryCode: "US", flag: "🇺🇸", continent: .northAmerica, latitude: 29.9511, longitude: -90.0715, tagline: "Jazz, gumbo and balconies", landmark: "French Quarter", artSeed: 2083),
        CatalogCity(id: "toronto-ca", name: "Toronto", country: "Canada", countryCode: "CA", flag: "🇨🇦", continent: .northAmerica, latitude: 43.6532, longitude: -79.3832, tagline: "A mosaic city by the lake", landmark: "CN Tower", artSeed: 2120),
        CatalogCity(id: "vancouver-ca", name: "Vancouver", country: "Canada", countryCode: "CA", flag: "🇨🇦", continent: .northAmerica, latitude: 49.2827, longitude: -123.1207, tagline: "Mountains meet the Pacific", landmark: "Stanley Park", artSeed: 2157),
        CatalogCity(id: "mexico-city-mx", name: "Mexico City", country: "Mexico", countryCode: "MX", flag: "🇲🇽", continent: .northAmerica, latitude: 19.4326, longitude: -99.1332, tagline: "Aztec roots, vast avenues", landmark: "Zócalo", artSeed: 2194),
        CatalogCity(id: "oaxaca-mx", name: "Oaxaca", country: "Mexico", countryCode: "MX", flag: "🇲🇽", continent: .northAmerica, latitude: 17.0732, longitude: -96.7266, tagline: "Mezcal, markets and colour", landmark: "Monte Albán", artSeed: 2231),
        CatalogCity(id: "havana-cu", name: "Havana", country: "Cuba", countryCode: "CU", flag: "🇨🇺", continent: .northAmerica, latitude: 23.1136, longitude: -82.3666, tagline: "Classic cars and Malecón sunsets", landmark: "Old Havana", artSeed: 2268),
        CatalogCity(id: "lima-pe", name: "Lima", country: "Peru", countryCode: "PE", flag: "🇵🇪", continent: .southAmerica, latitude: -12.0464, longitude: -77.0428, tagline: "A culinary capital on the Pacific", landmark: "Plaza Mayor", artSeed: 2305),
        CatalogCity(id: "cusco-pe", name: "Cusco", country: "Peru", countryCode: "PE", flag: "🇵🇪", continent: .southAmerica, latitude: -13.532, longitude: -71.9675, tagline: "Inca stonework, Andean air", landmark: "Sacsayhuamán", artSeed: 2342),
        CatalogCity(id: "santiago-cl", name: "Santiago", country: "Chile", countryCode: "CL", flag: "🇨🇱", continent: .southAmerica, latitude: -33.4489, longitude: -70.6693, tagline: "Andes backdrop, wine valleys", landmark: "Cerro San Cristóbal", artSeed: 2379),
        CatalogCity(id: "buenos-aires-ar", name: "Buenos Aires", country: "Argentina", countryCode: "AR", flag: "🇦🇷", continent: .southAmerica, latitude: -34.6037, longitude: -58.3816, tagline: "Tango, steaks and bookshops", landmark: "La Boca", artSeed: 2416),
        CatalogCity(id: "rio-de-janeiro-br", name: "Rio de Janeiro", country: "Brazil", countryCode: "BR", flag: "🇧🇷", continent: .southAmerica, latitude: -22.9068, longitude: -43.1729, tagline: "Mountains, beaches and samba", landmark: "Christ the Redeemer", artSeed: 2453),
        CatalogCity(id: "cartagena-co", name: "Cartagena", country: "Colombia", countryCode: "CO", flag: "🇨🇴", continent: .southAmerica, latitude: 10.391, longitude: -75.4794, tagline: "Caribbean colonial colour", landmark: "Walled City", artSeed: 2490),
        CatalogCity(id: "quito-ec", name: "Quito", country: "Ecuador", countryCode: "EC", flag: "🇪🇨", continent: .southAmerica, latitude: -0.1807, longitude: -78.4678, tagline: "Equatorial old town", landmark: "Basílica del Voto Nacional", artSeed: 2527),
        CatalogCity(id: "sydney-au", name: "Sydney", country: "Australia", countryCode: "AU", flag: "🇦🇺", continent: .oceania, latitude: -33.8688, longitude: 151.2093, tagline: "Harbour sails and surf beaches", landmark: "Sydney Opera House", artSeed: 2564),
        CatalogCity(id: "melbourne-au", name: "Melbourne", country: "Australia", countryCode: "AU", flag: "🇦🇺", continent: .oceania, latitude: -37.8136, longitude: 144.9631, tagline: "Laneways, coffee and sport", landmark: "Flinders Street Station", artSeed: 2601),
        CatalogCity(id: "auckland-nz", name: "Auckland", country: "New Zealand", countryCode: "NZ", flag: "🇳🇿", continent: .oceania, latitude: -36.8485, longitude: 174.7633, tagline: "City of sails", landmark: "Sky Tower", artSeed: 2638),
        CatalogCity(id: "queenstown-nz", name: "Queenstown", country: "New Zealand", countryCode: "NZ", flag: "🇳🇿", continent: .oceania, latitude: -45.0312, longitude: 168.6626, tagline: "Alpine lake adventure", landmark: "Lake Wakatipu", artSeed: 2675),
        CatalogCity(id: "suva-fj", name: "Suva", country: "Fiji", countryCode: "FJ", flag: "🇫🇯", continent: .oceania, latitude: -18.1248, longitude: 178.4501, tagline: "South Pacific crossroads", landmark: "Suva Municipal Market", artSeed: 2712),
    ]

    static func city(id: String) -> CatalogCity? { all.first { $0.id == id } }
    static func city(named name: String) -> CatalogCity? {
        all.first { $0.name.caseInsensitiveCompare(name) == .orderedSame }
    }
    static func search(_ query: String) -> [CatalogCity] {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !q.isEmpty else { return all }
        return all.filter {
            $0.name.lowercased().contains(q) || $0.country.lowercased().contains(q)
                || $0.landmark.lowercased().contains(q) || $0.continent.rawValue.lowercased().contains(q)
        }
    }
    static var countries: [String] { Array(Set(all.map(\.country))).sorted() }
    static func catalogCities(inCountry country: String) -> [CatalogCity] {
        all.filter { $0.country == country }
    }
}
