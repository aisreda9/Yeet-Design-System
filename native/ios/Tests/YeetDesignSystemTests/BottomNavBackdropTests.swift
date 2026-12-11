import XCTest
import SwiftUI
import UIKit
import CryptoKit
@testable import YeetDesignSystem

/// Garderob I-0255: у `YeetBottomNav` подложка выключается (`backdrop: false`), заливка капсулы — параметр.
/// Умолчание — вид прежний побайтно (хэши PNG сняты на 53b9cf5 этим же рендером).
@MainActor
final class BottomNavBackdropTests: XCTestCase {
    private func png<V: View>(_ v: V) throws -> Data {
        let r = ImageRenderer(content: v.frame(width: 393, height: 140, alignment: .bottom).environment(\.colorScheme, .light))
        r.scale = 2
        return try XCTUnwrap(r.uiImage?.pngData())
    }
    private func хэш(_ d: Data) -> String { SHA256.hash(data: d).map { String(format: "%02x", $0) }.joined() }

    func test_умолчание_побайтноКакНа53b9cf5() throws {
        let т = [try хэш(png(YeetBottomNav(active: .constant(.today), topFade: false))),
                 try хэш(png(YeetBottomNav(active: .constant(.wardrobe), fab: true)))]
        XCTAssertEqual(т, Self.эталон)
    }
    /// Сняты на 53b9cf5, iPhone 15 (iOS 17.5), масштаб 2: «Сегодня» без затухания; «Гардероб» с FAB и затуханием.
    static let эталон: [String] = [
        "aa5c9835bd7182308e621dceb7191790a6ea0e6e22dadba3e603b4eb6dff93e6",
        "03c6c5d7ee399d3ca96608cd78378ba9c000595f3e2b0e32ccbe495fce3e5f70",
    ]

    /// `backdrop: false`: углы полосы (вне капсулы, на всю ширину экрана) не закрашены — контент под ними виден.
    func test_безПодложки_поБокамКапсулыПрозрачно() throws {
        func альфаУгла(_ v: some View) throws -> UInt8 {
            let r = ImageRenderer(content: v.frame(width: 393, height: 140, alignment: .bottom)); r.scale = 1
            let cg = try XCTUnwrap(r.cgImage); var б = [UInt8](repeating: 0, count: 4)
            let c = try XCTUnwrap(CGContext(data: &б, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                                            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
            c.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))   // левый нижний пиксель (x 0 — вне капсулы)
            return б[3]
        }
        XCTAssertEqual(try альфаУгла(YeetBottomNav(active: .constant(.today), topFade: false, backdrop: false,
                                                   barBackground: AnyShapeStyle(.ultraThinMaterial))), 0, "🔴 подложка осталась")
        XCTAssertEqual(try альфаУгла(YeetBottomNav(active: .constant(.today), topFade: false)), 255, "контроль: с подложкой угол закрашен")
    }
}
