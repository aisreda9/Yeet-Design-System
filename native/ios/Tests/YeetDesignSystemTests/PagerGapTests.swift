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

    /// Лента без `gap` — страницы через 20, как в 196a1f0 (раскладка прежней ленты, iOS 16).
    func test_лентаБезGap_через20() {
        let p = YeetOutfitPager(looks: looks, axis: .horizontal, defaultIndex: 1)
        XCTAssertEqual(p.placement(1, side: 353), P(x: 373))
        XCTAssertEqual(p.placement(-1, side: 353), P(x: -373))
    }

    /// Лента на `ScrollView` (Garderob I-0250): без `page` — страница во всю ширину (≤ 353), поля нет, сосед за краем.
    func test_лентаБезPage_страницаВоВсюШирину() {
        let p = YeetOutfitPager(looks: looks, axis: .horizontal, defaultIndex: 1)
        XCTAssertEqual(p.stripSide(313), 313)
        XCTAssertEqual(p.stripSide(393), 353)
        XCTAssertEqual(p.stripTrailing(313), 0)
    }

    /// Лента `page: 313, leadingInset: 20, gap: 12` на экране 393: сосед выглядывает на 48, справа поле 60 (зазор + 48).
    func test_лентаPage313_выглядывает48() {
        let p = YeetOutfitPager(looks: looks, axis: .horizontal, gap: 12, defaultIndex: 1, page: 313, leadingInset: 20)
        XCTAssertEqual(p.stripSide(393), 313)
        XCTAssertEqual(p.stripTrailing(393), 60)
        XCTAssertEqual(p.stripTrailing(393) - 12, 48)
        XCTAssertEqual(p.stripTrailing(375) - 12, 30, "SE: сосед выглядывает на 30")
    }

    /// Область жеста: стопка — рамка коллажа (как было); лента — без формы на весь пейджер, касания ловят плитки,
    /// в том числе выглядывающий сосед. Дойдёт ли касание до жеста — только на устройстве (XCUITest в пакете нет).
    func test_областьЖеста_стопкаРамка_лентаПоПлиткам() throws {
        let корень = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let т = try String(contentsOf: корень.appendingPathComponent("Sources/YeetDesignSystem/Organisms/OutfitPager.swift"), encoding: .utf8)
        XCTAssertTrue(т.contains(".modifier(YeetPagerHitArea(axis: axis))"))
        XCTAssertTrue(т.contains("if axis == .vertical { content.contentShape(Rectangle()) } else { content }"))
        XCTAssertFalse(т.contains("        .contentShape(Rectangle())\n        .modifier(YeetPagerGesture("), "лента снова ловит жест только рамкой карточки")
    }
}
