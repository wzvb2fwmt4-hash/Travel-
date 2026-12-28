import SwiftUI
import UIKit

struct CityCard: View {
    let city: VisitedCity
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .bottomTrailing) {
                CityArtworkView(seed: city.artSeed, height: 118)
                StampView(title: city.name, subtitle: city.country,
                          date: city.dateVisited, seed: city.artSeed, size: 74)
                    .padding(8)
                    .background(Circle().fill(Palette.paper.opacity(0.55)))
                    .padding(6)
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(city.flag)
                    Text(city.name).font(AppFont.display(20)).foregroundStyle(Palette.forest)
                }
                Text("\(city.country) · \(city.dateVisited.shortEditorial)")
                    .font(AppFont.body(13)).foregroundStyle(Palette.mutedInk)
                if city.rating > 0 {
                    RatingView(rating: .constant(city.rating), editable: false)
                        .font(.system(size: 11))
                }
                if city.visitCount > 1 {
                    Text("\(city.visitCount) visits")
                        .font(AppFont.eyebrow(10)).tracking(1.2)
                        .foregroundStyle(Palette.terracotta)
                }
            }
            .padding(14)
        }
        .background(Palette.paper, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous)
            .stroke(Palette.forest.opacity(0.10), lineWidth: 1))
        .shadow(color: Palette.forest.opacity(0.07), radius: 12, y: 5)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

struct CatalogCityRow: View {
    let city: CatalogCity
    var badge: String?
    var body: some View {
        HStack(spacing: 14) {
            CityArtworkView(seed: city.artSeed, height: 54)
                .frame(width: 74)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text("\(city.flag)  \(city.name)")
                    .font(AppFont.display(18)).foregroundStyle(Palette.forest)
                Text("\(city.country) · \(city.landmark)")
                    .font(AppFont.body(13)).foregroundStyle(Palette.mutedInk)
                    .lineLimit(1)
            }
            Spacer()
            if let badge {
                Text(badge.uppercased())
                    .font(AppFont.eyebrow(9)).tracking(1.2)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Palette.sage.opacity(0.35), in: Capsule())
                    .foregroundStyle(Palette.forest)
            }
        }
        .padding(.vertical, 4)
    }
}

/// Photo from stored data, or the city's artwork as an elegant fallback.
struct MemoryPhotoView: View {
    let photoData: Data?
    let artSeed: Int
    var height: CGFloat = 220
    var body: some View {
        if let photoData, let image = UIImage(data: photoData) {
            Image(uiImage: image)
                .resizable().scaledToFill()
                .frame(height: height).clipped()
        } else {
            CityArtworkView(seed: artSeed, height: height)
        }
    }
}
