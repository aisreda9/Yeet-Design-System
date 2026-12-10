import XCTest
import SwiftUI
import CryptoKit
@testable import YeetDesignSystem

/// Garderob I-0250: лента ушла на `ScrollView`, стопка не должна измениться ни на пиксель. Хэши PNG сняты с 2658b3d
/// (до правки) этим же рендером — литералы, а не вычисление нынешним кодом.
@MainActor
final class PagerStackSnapshotTests: XCTestCase {
    private func looks(_ ids: [String]) -> [YeetPagerLook] {
        ids.enumerated().map { i, id in
            YeetPagerLook(id: id, items: [
                YeetCollageItem(kind: .outerwear, x: 30, y: 30, size: 130, color: [.beige, .grey, .red][i % 3]),
                YeetCollageItem(kind: .bottom, x: 55, y: 66, size: 120, color: [.blue, .black, .black][i % 3]),
                YeetCollageItem(kind: .shoe, x: 78, y: 80, size: 72, color: [.black, .brown, .white][i % 3]),
            ], label: "Образ \(id)", name: id)
        }
    }

    private func хэш<V: View>(_ v: V, _ w: CGFloat, _ h: CGFloat) throws -> String {
        let r = ImageRenderer(content: v.frame(width: w, height: h).background(Color.white).environment(\.colorScheme, .light))
        r.scale = 2
        let png = try XCTUnwrap(r.uiImage?.pngData())
        return SHA256.hash(data: png).map { String(format: "%02x", $0) }.joined()
    }

    /// Хэши четырёх видов стопки; на 2658b3d их выписали в `эталон`.
    private func текущие() throws -> [String] {
        [
            try хэш(YeetOutfitPager(looks: looks(["a", "b", "c"]), defaultIndex: 1,
                                    stamp: AnyView(YeetStamp(label: "Надеть") {})), 353, 585),
            try хэш(YeetOutfitPager(looks: looks(["a", "b", "c"]), preview: 150, defaultIndex: 1,
                                    stamp: AnyView(YeetStamp(label: "Сохранить") {}),
                                    skip: AnyView(YeetStamp(label: "Не нравится", tone: .secondary) {}),
                                    trailing: AnyView(Text("Досмотрели все образы"))), 353, 693),
            try хэш(YeetOutfitPager(looks: looks(["a", "b", "c", "d"]), defaultIndex: 0, loop: true), 353, 585),
            try хэш(YeetOutfitPager(looks: looks(["a"]), defaultIndex: 0), 353, 585),
        ]
    }

    /// Сняты на 2658b3d, iPhone 15 (iOS 17.5), масштаб 2: главная, «Удиви меня», по кругу, один образ.
    static let эталон: [String] = [
        "a98e9ab068befb0d2b67d231d796b16b88a3592c362fd53a4bd21a93d1bb55fa",
        "64f4dc5c73b7574005cba13eb3dc1bb5a1b40cc5f2c8fe120523b2d1e08370d6",
        "638827df1f9f020e0f778b723e90f29e374a2dfe95ad01daabdbe5f252256e65",
        "76c16980d0c31ee59b9bcfe0bd97b791dd16538730b422659544c814b905363e",
    ]

    func test_стопка_побайтноКакНа2658b3d() throws {
        let т = try текущие()
        print("PAGER_STACK_HASHES", т.joined(separator: ","))
        XCTAssertEqual(т, Self.эталон, "🔴 стопка (главная / «Удиви меня» / по кругу / один образ) изменилась")
    }
}
