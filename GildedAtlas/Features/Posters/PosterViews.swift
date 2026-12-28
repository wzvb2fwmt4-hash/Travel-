import SwiftUI
import UIKit

enum PosterKind: String, CaseIterable, Identifiable {
    case worldMap = "My World Map"
    case countries = "Countries I've Visited"
    case cities = "Cities I've Visited"
    case travelYear = "My Travel Year"
    case bucketList = "My Travel Bucket List"
    case passport = "My Personal Travel Passport"
    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .worldMap: "globe.europe.africa"
        case .countries: "flag"
        case .cities: "building.2"
        case .travelYear: "calendar"
        case .bucketList: "sparkles"
        case .passport: "seal"
        }
    }
}

/// A print-ready poster (rendered at 3x for a high-resolution PNG / PDF).
struct PosterView: View {
    let kind: PosterKind
    let stats: TravelStats
    let travellerName: String

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Eyebrow(text: "The Gilded Atlas")
                    Text(kind.rawValue)
                        .font(AppFont.display(34)).foregroundStyle(Palette.forest)
                    Text(travellerName.isEmpty ? "A personal travel passport" : "The travels of \(travellerName)")
                        .foregroundStyle(Palette.mutedInk)
                }
                Spacer()
                Image(systemName: kind.symbol)
                    .font(.system(size: 34, weight: .light))
                    .foregroundStyle(Palette.terracotta)
            }

            switch kind {
            case .worldMap, .passport:
                stampGrid
                headlineStats
            case .countries:
                posterList(stats.countries.map { country in
                    let flag = stats.cities(inCountry: country).first?.flag ?? "🏳️"
                    let count = stats.cities(inCountry: country).count
                    return "\(flag)  \(country) — \(count) \(count == 1 ? "city" : "cities")"
                })
                headlineStats
            case .cities:
                posterList(stats.cities.sorted { $0.dateVisited < $1.dateVisited }.map {
                    "\($0.flag)  \($0.name), \($0.country) · \($0.dateVisited.year)"
                })
            case .travelYear:
                let year = stats.cities.map(\.dateVisited.year).max() ?? Date().year
                let yearCities = stats.cities.filter { $0.dateVisited.year == year }
                Text("\(year): \(yearCities.count) new \(yearCities.count == 1 ? "city" : "cities")")
                    .font(AppFont.display(24)).foregroundStyle(Palette.terracotta)
                posterList(yearCities.map { "\($0.flag)  \($0.name), \($0.country)" })
                headlineStats
            case .bucketList:
                posterList(stats.wishlist.filter { !$0.isVisited }.map {
                    "\($0.flag)  \($0.name), \($0.country)"
                })
            }

            Spacer(minLength: 0)
            HStack {
                Text("\(stats.worldPercentText) of the world explored")
                    .font(AppFont.body(14, weight: .semibold)).foregroundStyle(Palette.forest)
                Spacer()
                Text(Date().formatted(.dateTime.month(.wide).year()))
                    .font(AppFont.body(13)).foregroundStyle(Palette.mutedInk)
            }
        }
        .padding(34)
        .frame(width: 640, height: 820, alignment: .topLeading)
        .background(
            ZStack {
                Palette.ivory
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(Palette.gold.opacity(0.55), lineWidth: 2)
                    .padding(14)
            }
        )
    }

    private var stampGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 12) {
            ForEach(stats.cities.prefix(12)) { city in
                StampView(title: city.name, subtitle: city.country,
                          date: city.dateVisited, seed: city.artSeed, size: 118)
            }
        }
    }

    private var headlineStats: some View {
        HStack(spacing: 18) {
            StatBlock(value: "\(stats.countryCount)", label: "Countries")
            StatBlock(value: "\(stats.cityCount)", label: "Cities")
            StatBlock(value: "\(stats.continentCount)", label: "Continents")
            StatBlock(value: "\(stats.tripCount)", label: "Trips")
        }
        .padding(18)
        .background(Palette.paper.opacity(0.9), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func posterList(_ lines: [String]) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            if lines.isEmpty {
                Text("Nothing here yet — the next stamp awaits.")
                    .foregroundStyle(Palette.mutedInk)
            }
            ForEach(Array(lines.prefix(18).enumerated()), id: \.offset) { _, line in
                Text(line).font(AppFont.display(19)).foregroundStyle(Palette.forest)
            }
            if lines.count > 18 {
                Text("…and \(lines.count - 18) more")
                    .foregroundStyle(Palette.terracotta)
            }
        }
    }
}

enum PosterExporter {
    @MainActor
    static func pngURL(kind: PosterKind, stats: TravelStats, travellerName: String) -> URL? {
        let renderer = ImageRenderer(content: PosterView(kind: kind, stats: stats, travellerName: travellerName))
        renderer.scale = 3   // 1920 × 2460 px
        guard let image = renderer.uiImage, let data = image.pngData() else { return nil }
        return write(data, named: fileName(kind: kind, ext: "png"))
    }

    @MainActor
    static func pdfURL(kind: PosterKind, stats: TravelStats, travellerName: String) -> URL? {
        let renderer = ImageRenderer(content: PosterView(kind: kind, stats: stats, travellerName: travellerName))
        renderer.scale = 3
        guard let image = renderer.uiImage else { return nil }
        let pageRect = CGRect(x: 0, y: 0, width: 640, height: 820)
        let pdfRenderer = UIGraphicsPDFRenderer(bounds: pageRect)
        let data = pdfRenderer.pdfData { context in
            context.beginPage()
            image.draw(in: pageRect)
        }
        return write(data, named: fileName(kind: kind, ext: "pdf"))
    }

    private static func fileName(kind: PosterKind, ext: String) -> String {
        let slug = kind.rawValue.lowercased()
            .replacingOccurrences(of: "'", with: "")
            .replacingOccurrences(of: " ", with: "-")
        return "gilded-atlas-\(slug).\(ext)"
    }

    private static func write(_ data: Data, named name: String) -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        do {
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }
}

struct PostersView: View {
    let stats: TravelStats
    @AppStorage("travellerName") private var travellerName = ""
    @State private var selected: PosterKind = .passport
    @State private var pngURL: URL?
    @State private var pdfURL: URL?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                SectionHeader(eyebrow: "Shareable posters", title: "Print your travels")
                Text("Pick a poster, then export a high-resolution PNG or a PDF to share or frame.")
                    .foregroundStyle(Palette.mutedInk)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(PosterKind.allCases) { kind in
                            Button {
                                selected = kind
                                refreshExports()
                            } label: {
                                Label(kind.rawValue, systemImage: kind.symbol)
                                    .font(AppFont.body(14, weight: .semibold))
                                    .padding(.horizontal, 14).padding(.vertical, 9)
                                    .background(selected == kind ? Palette.forest : Palette.paper,
                                                in: Capsule())
                                    .foregroundStyle(selected == kind ? Palette.ivory : Palette.forest)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                PosterView(kind: selected, stats: stats, travellerName: travellerName)
                    .scaleEffect(0.52)
                    .frame(width: 640 * 0.52, height: 820 * 0.52)
                    .frame(maxWidth: .infinity)
                    .shadow(color: Palette.forest.opacity(0.14), radius: 18, y: 8)

                HStack(spacing: 12) {
                    if let pngURL {
                        ShareLink(item: pngURL) {
                            Label("Share PNG", systemImage: "photo")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent).tint(Palette.forest)
                    }
                    if let pdfURL {
                        ShareLink(item: pdfURL) {
                            Label("Share PDF", systemImage: "doc.richtext")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered).tint(Palette.terracotta)
                    }
                }
                Button {
                    refreshExports()
                } label: {
                    Label("Re-render exports", systemImage: "arrow.clockwise")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered).tint(Palette.moss)
            }
            .padding(20)
            .frame(maxWidth: 900)
            .frame(maxWidth: .infinity)
        }
        .paperBackground()
        .navigationTitle("Posters")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { refreshExports() }
    }

    private func refreshExports() {
        pngURL = PosterExporter.pngURL(kind: selected, stats: stats, travellerName: travellerName)
        pdfURL = PosterExporter.pdfURL(kind: selected, stats: stats, travellerName: travellerName)
    }
}
