import XCTest
import SwiftUI
import UIKit
@testable import YeetDesignSystem

/// Garderob I-0245: `YeetBottomNav(topFade:)` — the fade band above the bar is on by default (unchanged) and can be
/// turned off; then the content right above the bar is not washed out.
@MainActor
final class BottomNavFadeTests: XCTestCase {
    private static let contentHeight: CGFloat = 200

    /// Red content, the bar right under it; returns the RGB of the pixel `above` pt over the top of the bar.
    private func pixel(topFade: Bool, above: CGFloat) throws -> (r: Int, g: Int, b: Int) {
        let view = VStack(spacing: 0) {
            Color.red.frame(height: Self.contentHeight)
            YeetBottomNav(active: .constant(.today), topFade: topFade)
        }
        .frame(width: 393)
        .environment(\.colorScheme, .light)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1
        let image = try XCTUnwrap(renderer.cgImage)
        var px = [UInt8](repeating: 0, count: 4)
        let ctx = CGContext(data: &px, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        let y = Int(Self.contentHeight - above)   // from the top of the image
        ctx.draw(image, in: CGRect(x: -196, y: -(image.height - 1 - y), width: image.width, height: image.height))
        return (Int(px[0]), Int(px[1]), Int(px[2]))
    }

    /// Washing toward `bgCanvas` (white in light) raises green over the content's own value far from the bar. The bar's
    /// floating shadow may darken the last points slightly — that is not a fade.
    private func washing(topFade: Bool, above: CGFloat) throws -> Int {
        let reference = try pixel(topFade: topFade, above: 150)
        return try pixel(topFade: topFade, above: above).g - reference.g
    }

    func test_default_hasFade() throws {
        XCTAssertEqual(YeetBottomNav.fadeHeight, 40)
        XCTAssertGreaterThan(try washing(topFade: true, above: 10), 60, "default: content 10 pt above the bar is washed")
    }

    func test_noFade_contentStaysUnwashed() throws {
        for above in [CGFloat(2), 10, 20, 38] {
            XCTAssertLessThan(try washing(topFade: false, above: above), 10,
                              "🔴 topFade: false still washes content \(above) pt above the bar")
        }
    }
}
