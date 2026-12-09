import XCTest
import SwiftUI
@testable import YeetDesignSystem

/// Garderob I-0231: зазор ленты `gap`, область жеста ленты. Умолчания не меняются — числа сняты с 196a1f0.
final class PagerGapTests: XCTestCase {
    private let looks = [YeetPagerLook(id: "a", items: []), YeetPagerLook(id: "b", items: []), YeetPagerLook(id: "c", items: [])]
    private typealias P = YeetOutfitPager.Placement

    func test_умолчание_зазор20() {
        XCTAssertEqual(YeetOutfitPager.defaultGap, 20)
    }

    /// Стопка без `gap` — раскладка 196a1f0: превью 96 сверху (y 0), коллаж на 116, превью снизу на 489.
    func test_стопкаБезGap_прежняяРаскладка() {
        let p = YeetOutfitPager(looks: looks, defaultIndex: 1)
        XCTAssertEqual(p.placement(0, side: 353), P(y: 116))
        XCTAssertEqual(p.placement(-1, side: 353), P(y: 0, scale: 96.0 / 353))
        XCTAssertEqual(p.placement(1, side: 353), P(y: 489, scale: 96.0 / 353))
        let удивиМеня = YeetOutfitPager(looks: looks, preview: 150, defaultIndex: 1)
        XCTAssertEqual(удивиМеня.placement(1, side: 353), P(y: 543, scale: 150.0 / 353))
    }

    /// Лента без `gap` — страницы через 20, как в 196a1f0.
    func test_лентаБезGap_через20() {
        let p = YeetOutfitPager(looks: looks, axis: .horizontal, defaultIndex: 1)
        XCTAssertEqual(p.placement(1, side: 353), P(x: 373))
        XCTAssertEqual(p.placement(-1, side: 353), P(x: -373))
    }

    /// Лента `gap: 12`, карточка 313: сосед на x = 325 → на экране 393 с полем 20 выглядывает на 48.
    func test_лентаGap12_соседНа325_выглядывает48() {
        let p = YeetOutfitPager(looks: looks, axis: .horizontal, gap: 12, defaultIndex: 1)
        XCTAssertEqual(p.placement(1, side: 313), P(x: 325))
        XCTAssertEqual(393 - (20 + 325), 48)
    }

    /// Область жеста: стопка — рамка коллажа; лента — плюс сосед с каждой стороны.
    func test_областьЖеста_стопкаРамка_лентаСоседи() {
        let r = CGRect(x: 0, y: 0, width: 313, height: 313)
        XCTAssertEqual(YeetPagerHitShape(axis: .vertical, gap: 20).path(in: r).boundingRect, r)
        XCTAssertEqual(YeetPagerHitShape(axis: .horizontal, gap: 12).path(in: r).boundingRect,
                       CGRect(x: -325, y: 0, width: 963, height: 313))
    }

    /// Проводка: пейджер берёт область жеста из `YeetPagerHitShape`, а не прямоугольник карточки.
    func test_пейджерБерётОбластьЖеста() throws {
        let корень = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let т = try String(contentsOf: корень.appendingPathComponent("Sources/YeetDesignSystem/Organisms/OutfitPager.swift"), encoding: .utf8)
        XCTAssertTrue(т.contains(".contentShape(YeetPagerHitShape(axis: axis, gap: gap))"))
        XCTAssertFalse(т.contains("        .contentShape(Rectangle())\n        .modifier(YeetPagerGesture("))
    }
}
