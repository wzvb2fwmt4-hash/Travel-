import SwiftUI

/// Original design system for The Gilded Atlas.
/// Cream / ivory paper, deep botanical green, muted terracotta.
enum Palette {
    static let ivory = Color(red: 0.980, green: 0.965, blue: 0.925)
    static let cream = Color(red: 0.953, green: 0.918, blue: 0.843)
    static let paper = Color(red: 0.992, green: 0.984, blue: 0.961)
    static let forest = Color(red: 0.106, green: 0.227, blue: 0.173)
    static let moss = Color(red: 0.278, green: 0.427, blue: 0.337)
    static let sage = Color(red: 0.639, green: 0.714, blue: 0.624)
    static let terracotta = Color(red: 0.737, green: 0.408, blue: 0.282)
    static let clay = Color(red: 0.851, green: 0.620, blue: 0.471)
    static let gold = Color(red: 0.761, green: 0.596, blue: 0.325)
    static let ink = Color(red: 0.145, green: 0.133, blue: 0.110)
    static let mutedInk = Color(red: 0.435, green: 0.408, blue: 0.361)
}

enum AppFont {
    static func display(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }
    static func body(_ size: CGFloat = 16, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .default)
    }
    static func eyebrow(_ size: CGFloat = 11) -> Font {
        .system(size: size, weight: .bold, design: .default)
    }
}

struct PaperBackground: ViewModifier {
    func body(content: Content) -> some View {
        content.background(
            LinearGradient(colors: [Palette.ivory, Palette.cream.opacity(0.65)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
        )
    }
}

extension View {
    func paperBackground() -> some View { modifier(PaperBackground()) }

    func editorialCard() -> some View {
        self.padding(18)
            .background(Palette.paper.opacity(0.92), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Palette.forest.opacity(0.10), lineWidth: 1))
            .shadow(color: Palette.forest.opacity(0.07), radius: 14, y: 6)
    }
}

struct Eyebrow: View {
    let text: String
    var color: Color = Palette.terracotta
    var body: some View {
        Text(text.uppercased())
            .font(AppFont.eyebrow())
            .tracking(2.2)
            .foregroundStyle(color)
    }
}

struct SectionHeader: View {
    let eyebrow: String
    let title: String
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Eyebrow(text: eyebrow)
            Text(title)
                .font(AppFont.display(28))
                .foregroundStyle(Palette.forest)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct StatBlock: View {
    let value: String
    let label: String
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(value).font(AppFont.display(30)).foregroundStyle(Palette.forest)
            Text(label.uppercased())
                .font(AppFont.eyebrow(10)).tracking(1.6)
                .foregroundStyle(Palette.mutedInk)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct EmptyStateView: View {
    let symbol: String
    let title: String
    let message: String
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 34, weight: .light))
                .foregroundStyle(Palette.terracotta)
            Text(title).font(AppFont.display(22)).foregroundStyle(Palette.forest)
            Text(message)
                .font(AppFont.body(15)).foregroundStyle(Palette.mutedInk)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .editorialCard()
    }
}

struct RatingView: View {
    @Binding var rating: Int
    var editable = true
    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...5, id: \.self) { star in
                Button {
                    if editable { rating = star }
                } label: {
                    Image(systemName: star <= rating ? "star.fill" : "star")
                        .foregroundStyle(star <= rating ? Palette.gold : Palette.sage)
                }
                .buttonStyle(.plain)
                .disabled(!editable)
                .accessibilityLabel("\(star) stars")
            }
        }
    }
}

extension Date {
    var editorial: String {
        formatted(.dateTime.day().month(.wide).year())
    }
    var shortEditorial: String {
        formatted(.dateTime.day().month(.abbreviated).year())
    }
    var year: Int { Calendar.current.component(.year, from: self) }
}
