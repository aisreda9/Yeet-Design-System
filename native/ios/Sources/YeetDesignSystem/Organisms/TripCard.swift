import SwiftUI

/// Trip card (React: `TripCard`, Figma trip-card `1036:5342`, Type=Trip): city in H3, meta in secondary Body (up to two
/// lines), and an items slot at the bottom with up to three rotated photos that bleed past the edges and are clipped by
/// the card (Figma: trip-card · art `1371:42845`). Default width 173 (two-column grid), height 220; pass a width for a
/// full-row card (Garderob home: 353). Photos come in as ready `Image`s — the package loads no images. Taps are handled
/// by the caller (`onTapGesture`). Type=Add is not ported.
public struct YeetTripCard: View {
    public static let defaultWidth: CGFloat = 173
    public static let height: CGFloat = 220
    /// Items slot: from 96 pt below the top to the bottom of the card (173 × 124 in Figma); stretches horizontally.
    static let itemsTop: CGFloat = 96
    public static let maxPhotos = 3
    /// Collage slots in 173 × 124 slot coordinates: center, size, rotation (CSS `.y-trip-card__photo--N`).
    /// On a wider card the horizontal centers scale with the width; sizes do not.
    static let slots: [(center: CGPoint, size: CGSize, degrees: Double)] = [
        (CGPoint(x: 19, y: 97), CGSize(width: 129, height: 171), 28),
        (CGPoint(x: 153, y: 123), CGSize(width: 113, height: 151), -30),
        (CGPoint(x: 89, y: 31), CGSize(width: 72, height: 96), 38),
    ]

    private let city: String
    private let meta: [String]
    private let photos: [Image]
    private let width: CGFloat

    /// - Parameters:
    ///   - meta: meta lines; the first two are shown (e.g. dates and "12 items · 8 outfits").
    ///   - photos: cut-out item photos; the first three are shown.
    public init(city: String, meta: [String], photos: [Image] = [], width: CGFloat? = nil) {
        self.city = city
        self.meta = Array(meta.prefix(2))
        self.photos = Array(photos.prefix(Self.maxPhotos))
        self.width = width ?? Self.defaultWidth
    }

    public var body: some View {
        ZStack(alignment: .topLeading) {
            items
                .frame(width: width, height: Self.height - Self.itemsTop)
                .clipped()
                .offset(y: Self.itemsTop)
            VStack(alignment: .leading, spacing: YeetSpace.s8) {
                Text(city)
                    .yeetText(YeetType.h3)
                    .foregroundStyle(YeetColor.textPrimary)
                    .lineLimit(1)
                if !meta.isEmpty {
                    Text(meta.joined(separator: "\n"))
                        .yeetText(YeetType.body)
                        .foregroundStyle(YeetColor.textSecondary)
                        .lineLimit(2)
                }
            }
            .padding(YeetSpace.s16)
        }
        .frame(width: width, height: Self.height, alignment: .topLeading)
        .background(YeetColor.bgSubtle)
        .clipShape(RoundedRectangle(cornerRadius: YeetRadius.lg, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: YeetRadius.lg, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(([city] + meta).joined(separator: ", "))
        .accessibilityAddTraits(.isButton)
    }

    /// Items slot; empty when there are no photos.
    private var items: some View {
        let k = width / Self.defaultWidth
        return ZStack(alignment: .topLeading) {
            Color.clear
            ForEach(Array(photos.enumerated()), id: \.offset) { i, photo in
                let s = Self.slots[i]
                photo
                    .resizable()
                    .scaledToFit()
                    .frame(width: s.size.width, height: s.size.height)
                    .rotationEffect(.degrees(s.degrees))
                    .position(x: s.center.x * k, y: s.center.y)
            }
        }
        .accessibilityHidden(true)
    }
}
