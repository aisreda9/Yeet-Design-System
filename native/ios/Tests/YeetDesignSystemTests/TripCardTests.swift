import XCTest
import SwiftUI
import UIKit
@testable import YeetDesignSystem

/// Garderob I-0244: `YeetTripCard` — 173 × 220 by default, full-row width on request, meta up to two lines,
/// items slot empty without photos, at most three photos.
@MainActor
final class TripCardTests: XCTestCase {
    private func size(_ card: YeetTripCard) -> CGSize {
        UIHostingController(rootView: card).sizeThatFits(in: CGSize(width: 1000, height: 1000))
    }

    private static func photo(_ color: UIColor) -> Image {
        Image(uiImage: UIGraphicsImageRenderer(size: CGSize(width: 60, height: 80)).image { ctx in
            color.setFill(); ctx.fill(CGRect(x: 0, y: 0, width: 60, height: 80))
        })
    }
    private static let photos = [photo(.systemRed), photo(.systemGreen), photo(.systemBlue), photo(.systemOrange)]

    /// Renders at @2x in light mode; saves a PNG when `TRIP_CARD_SNAPSHOT_DIR` is set.
    private func render(_ card: YeetTripCard, name: String) throws -> CGImage {
        let renderer = ImageRenderer(content: card.environment(\.colorScheme, .light))
        renderer.scale = 2
        let image = try XCTUnwrap(renderer.uiImage)
        if let dir = ProcessInfo.processInfo.environment["TRIP_CARD_SNAPSHOT_DIR"] {
            try image.pngData()?.write(to: URL(fileURLWithPath: dir).appendingPathComponent("\(name).png"))
        }
        return try XCTUnwrap(image.cgImage)
    }

    /// Distinct colors among pixels of the items slot (y ≥ 96 pt), sampled every 4 px.
    private func slotColors(_ image: CGImage) -> Set<UInt32> {
        let w = image.width, h = image.height
        var data = [UInt8](repeating: 0, count: w * h * 4)
        let ctx = CGContext(data: &data, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
        var colors = Set<UInt32>()
        let top = Int(YeetTripCard.itemsTop * 2) + 4, inset = 24   // skip the rounded corners
        for y in stride(from: top, to: h - inset, by: 4) {
            for x in stride(from: inset, to: w - inset, by: 4) {
                let i = (y * w + x) * 4
                colors.insert(UInt32(data[i]) << 16 | UInt32(data[i + 1]) << 8 | UInt32(data[i + 2]))
            }
        }
        return colors
    }

    func test_defaultSize_173x220() {
        let s = size(YeetTripCard(city: "Rome", meta: ["12–19 March", "12 items · 8 outfits"]))
        XCTAssertEqual(s.width, 173, accuracy: 0.5)
        XCTAssertEqual(s.height, 220, accuracy: 0.5)
    }

    func test_fullRowWidth_353() {
        let s = size(YeetTripCard(city: "Rome", meta: ["12–19 March"], width: 353))
        XCTAssertEqual(s.width, 353, accuracy: 0.5)
        XCTAssertEqual(s.height, 220, accuracy: 0.5)
    }

    /// One and two meta lines are drawn; a third is dropped. Measured as the lowest row of text ink above the items slot.
    func test_meta_oneAndTwoLines_thirdDropped() throws {
        func inkBottom(_ meta: [String]) throws -> Int {
            let image = try render(YeetTripCard(city: "Rome", meta: meta), name: "trip_card_meta_\(meta.count)")
            let w = image.width, h = image.height
            var data = [UInt8](repeating: 0, count: w * h * 4)
            let ctx = CGContext(data: &data, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
            var bottom = 0
            for y in 0..<Int(YeetTripCard.itemsTop * 2) {
                for x in stride(from: 32, to: w - 32, by: 2) where data[(y * w + x) * 4] < 160 { bottom = y }
            }
            return bottom / 2
        }
        let one = try inkBottom(["12–19 March"])
        let two = try inkBottom(["12–19 March", "2 items · 1 outfit"])
        let three = try inkBottom(["12–19 March", "2 items · 1 outfit", "third"])
        XCTAssertGreaterThan(one, 40, "city plus one meta line")
        XCTAssertEqual(two - one, 20, accuracy: 3, "second meta line adds one Body line (20)")
        XCTAssertEqual(three, two, accuracy: 1, "🔴 meta is limited to two lines")
    }

    /// Without photos the items slot is plain background; with photos it is not. Snapshots @2x.
    func test_slot_emptyWithoutPhotos_snapshots() throws {
        let empty = try render(YeetTripCard(city: "Rome", meta: ["12–19 March", "12 items · 8 outfits"]), name: "trip_card_no_photos")
        XCTAssertEqual(empty.width, 346); XCTAssertEqual(empty.height, 440)
        XCTAssertEqual(slotColors(empty).count, 1, "🔴 empty items slot is not plain background")

        let full = try render(YeetTripCard(city: "Rome", meta: ["12–19 March", "12 items · 8 outfits"],
                                           photos: Self.photos), name: "trip_card_three_photos")
        XCTAssertGreaterThan(slotColors(full).count, 3, "🔴 photos are not drawn in the items slot")

        let wide = try render(YeetTripCard(city: "Rome", meta: ["12–19 March", "12 items · 8 outfits"],
                                           photos: Self.photos, width: 353), name: "trip_card_353_three_photos")
        XCTAssertEqual(wide.width, 706)
    }

    /// At most three photos: the fourth (orange) never shows up.
    func test_atMostThreePhotos() throws {
        let image = try render(YeetTripCard(city: "Rome", meta: [], photos: Self.photos), name: "trip_card_four_given")
        let orange: UInt32 = {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            UIColor.systemOrange.resolvedColor(with: .init(userInterfaceStyle: .light)).getRed(&r, green: &g, blue: &b, alpha: &a)
            return UInt32((r * 255).rounded()) << 16 | UInt32((g * 255).rounded()) << 8 | UInt32((b * 255).rounded())
        }()
        let near = slotColors(image).contains { c in
            abs(Int(c >> 16) - Int(orange >> 16)) < 6 && abs(Int(c >> 8 & 0xFF) - Int(orange >> 8 & 0xFF)) < 6
                && abs(Int(c & 0xFF) - Int(orange & 0xFF)) < 6
        }
        XCTAssertFalse(near, "🔴 a fourth photo is drawn")
    }
}
