import XCTest
import SwiftUI
import UIKit
@testable import YeetDesignSystem

/// Garderob I-0232: место под плиткой ленты (`footerHeight`, `YeetPagerLook.footer`). Умолчание 0 — пейджер прежний.
@MainActor
final class PagerFooterTests: XCTestCase {
    private func looks(footer: Bool) -> [YeetPagerLook] {
        ["a", "b", "c"].map { id in
            let look = YeetPagerLook(id: id, items: [])
            return footer ? look.footer { Color.red } : look
        }
    }
    private func высота<V: View>(_ v: V, ширина: CGFloat) -> CGFloat {
        UIHostingController(rootView: v).sizeThatFits(in: CGSize(width: ширина, height: .greatestFiniteMagnitude)).height
    }

    func test_умолчание_местаНет() {
        XCTAssertEqual(YeetOutfitPager(looks: looks(footer: true), axis: .horizontal, defaultIndex: 0).footerSpace, 0)
        XCTAssertNil(YeetPagerLook(id: "a", items: []).footer)
    }

    /// Лента 313 с местом 64 — высота 377; без места — 313. Стопка место не берёт: 353 + 2 × 116 = 585.
    func test_высота_лентаПлюсМесто_стопкаПрежняя() {
        XCTAssertEqual(высота(YeetOutfitPager(looks: looks(footer: true), axis: .horizontal, footerHeight: 64, defaultIndex: 0), ширина: 313), 377)
        XCTAssertEqual(высота(YeetOutfitPager(looks: looks(footer: true), axis: .horizontal, defaultIndex: 0), ширина: 313), 313)
        XCTAssertEqual(высота(YeetOutfitPager(looks: looks(footer: true), footerHeight: 64, defaultIndex: 1), ширина: 353), 585)
        XCTAssertEqual(YeetOutfitPager(looks: looks(footer: true), footerHeight: 64, defaultIndex: 1).footerSpace, 0)
    }

    /// Содержимое под плиткой текущего — от 313 до 377 по высоте, во всю ширину карточки; над ним — плитка, не оно.
    func test_рендер_подТекущейПлиткой() throws {
        // Лента — `ScrollView` (I-0250): `ImageRenderer` его содержимое не рисует, снимаем окно.
        let окно = UIWindow(frame: CGRect(x: 0, y: 0, width: 313, height: 377))
        defer { окно.isHidden = true }
        окно.rootViewController = UIHostingController(rootView: YeetOutfitPager(looks: looks(footer: true), axis: .horizontal, gap: 12,
                                                                                 footerHeight: 64, defaultIndex: 0).frame(width: 313, height: 377))
        окно.makeKeyAndVisible()
        for _ in 0..<5 { окно.layoutIfNeeded(); RunLoop.current.run(until: Date().addingTimeInterval(0.05)) }
        let формат = UIGraphicsImageRendererFormat(); формат.scale = 1
        let img = try XCTUnwrap(UIGraphicsImageRenderer(bounds: окно.bounds, format: формат).image {
            окно.layer.render(in: $0.cgContext)
        }.cgImage)
        func красный(_ x: Int, _ y: Int) -> Bool {
            var b = [UInt8](repeating: 0, count: 4)
            let c = CGContext(data: &b, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                              space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            c.draw(img, in: CGRect(x: -x, y: y - img.height + 1, width: img.width, height: img.height))
            return b[0] > 200 && b[1] < 60 && b[2] < 60
        }
        XCTAssertTrue(красный(156, 345), "под плиткой нет содержимого")
        XCTAssertTrue(красный(5, 375))
        XCTAssertFalse(красный(156, 300), "содержимое залезло на плитку")
    }
}
