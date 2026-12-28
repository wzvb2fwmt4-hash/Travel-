import SwiftUI

/// Original, deterministic skyline illustration drawn with SwiftUI shapes.
/// The same seed always produces the same artwork, so every city has a
/// consistent collectible illustration without any bundled image assets.
struct CityArtworkView: View {
    let seed: Int
    var height: CGFloat = 150

    private var hues: [Color] {
        let palettes: [[Color]] = [
            [Palette.cream, Palette.clay, Palette.terracotta, Palette.forest],
            [Palette.ivory, Palette.sage, Palette.moss, Palette.forest],
            [Palette.cream, Palette.gold, Palette.clay, Palette.moss],
            [Palette.ivory, Palette.clay, Palette.sage, Palette.terracotta],
        ]
        return palettes[abs(seed) % palettes.count]
    }

    /// Tiny deterministic PRNG (linear congruential) seeded per city.
    private func values(count: Int) -> [Double] {
        var state = UInt64(abs(seed) &+ 7) &* 2_654_435_761
        return (0..<count).map { _ in
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Double((state >> 33) % 1000) / 1000.0
        }
    }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let randoms = values(count: 40)
            ZStack {
                LinearGradient(colors: [hues[0], hues[1].opacity(0.55)],
                               startPoint: .top, endPoint: .bottom)
                // Sun / moon disc
                Circle()
                    .fill(Palette.gold.opacity(0.85))
                    .frame(width: h * 0.34, height: h * 0.34)
                    .position(x: w * (0.22 + randoms[0] * 0.56), y: h * 0.30)
                // Distant hills
                Path { path in
                    path.move(to: CGPoint(x: 0, y: h * 0.78))
                    for i in 0...6 {
                        let x = w * CGFloat(i) / 6
                        let y = h * (0.62 + randoms[10 + i] * 0.16)
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                    path.addLine(to: CGPoint(x: w, y: h))
                    path.addLine(to: CGPoint(x: 0, y: h))
                    path.closeSubpath()
                }
                .fill(hues[2].opacity(0.45))
                // Skyline of towers with lit windows
                HStack(alignment: .bottom, spacing: w * 0.012) {
                    ForEach(0..<9, id: \.self) { i in
                        let towerH = h * (0.30 + randoms[20 + i] * 0.48)
                        ZStack(alignment: .top) {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(i % 3 == 0 ? hues[3] : hues[3].opacity(0.78))
                            if i % 3 == 1 {
                                // Dome
                                Circle().fill(hues[2])
                                    .frame(width: w * 0.055, height: w * 0.055)
                                    .offset(y: -w * 0.028)
                            }
                            VStack(spacing: 5) {
                                ForEach(0..<4, id: \.self) { row in
                                    HStack(spacing: 4) {
                                        ForEach(0..<2, id: \.self) { col in
                                            RoundedRectangle(cornerRadius: 1)
                                                .fill(Palette.ivory.opacity(
                                                    randoms[(i * 4 + row + col) % randoms.count] > 0.45 ? 0.9 : 0.25))
                                                .frame(width: 5, height: 7)
                                        }
                                    }
                                }
                            }
                            .padding(.top, 10)
                        }
                        .frame(width: w * 0.088, height: towerH)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .padding(.horizontal, w * 0.04)
                // Foreground band (water / promenade)
                Rectangle()
                    .fill(hues[3].opacity(0.9))
                    .frame(height: h * 0.07)
                    .frame(maxHeight: .infinity, alignment: .bottom)
            }
        }
        .frame(height: height)
        .clipped()
        .accessibilityHidden(true)
    }
}

/// Collectible passport stamp: double ring, city name, country, date,
/// slightly rotated like real ink on paper.
struct StampView: View {
    let title: String
    let subtitle: String
    let date: Date?
    var seed: Int = 0
    var size: CGFloat = 118

    private var ink: Color {
        [Palette.terracotta, Palette.forest, Palette.moss, Palette.gold][abs(seed) % 4]
    }
    private var rotation: Double { Double(abs(seed) % 13) - 6 }

    var body: some View {
        ZStack {
            Circle().stroke(ink.opacity(0.85), lineWidth: 2.4)
            Circle().stroke(ink.opacity(0.55), lineWidth: 1)
                .padding(7)
            VStack(spacing: 2) {
                Image(systemName: "globe.europe.africa")
                    .font(.system(size: size * 0.14, weight: .light))
                Text(title.uppercased())
                    .font(.system(size: size * 0.115, weight: .bold, design: .serif))
                    .lineLimit(1).minimumScaleFactor(0.55)
                Text(subtitle.uppercased())
                    .font(.system(size: size * 0.075, weight: .semibold))
                    .tracking(1.4)
                    .lineLimit(1).minimumScaleFactor(0.6)
                if let date {
                    Text(date.formatted(.dateTime.day().month(.abbreviated).year()).uppercased())
                        .font(.system(size: size * 0.07, weight: .medium, design: .monospaced))
                }
            }
            .foregroundStyle(ink)
            .padding(size * 0.14)
        }
        .frame(width: size, height: size)
        .rotationEffect(.degrees(rotation))
        .opacity(0.92)
        .accessibilityLabel("Passport stamp for \(title), \(subtitle)")
    }
}
