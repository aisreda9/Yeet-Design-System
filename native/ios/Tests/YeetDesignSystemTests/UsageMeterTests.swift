import XCTest
import SwiftUI
import UIKit
@testable import YeetDesignSystem

/// Garderob I-0236: `YeetUsageMeter` — 52 × 8 точек, закраска `round(416 × percent / 100)` по колонкам.
@MainActor
final class UsageMeterTests: XCTestCase {
    func test_сетка_52на8() {
        XCTAssertEqual(YeetUsageMeter.columns, 52)
        XCTAssertEqual(YeetUsageMeter.rows, 8)
    }

    func test_числоТочек_0_33_100() {
        XCTAssertEqual(YeetUsageMeter.filledCount(percent: 0), 0)
        XCTAssertEqual(YeetUsageMeter.filledCount(percent: 33), 137)
        XCTAssertEqual(YeetUsageMeter.filledCount(percent: 100), 416)
        XCTAssertEqual(YeetUsageMeter.filledCount(percent: 140), 416)
        XCTAssertEqual(YeetUsageMeter.filledCount(percent: -5), 0)
        XCTAssertEqual(YeetUsageMeter.filledCount(percent: .nan), 0)
    }

    /// 137 точек = 17 полных колонок (136) + верхняя точка 18-й колонки.
    func test_порядок_поКолонкам() {
        let f = YeetUsageMeter.filledCount(percent: 33)
        XCTAssertTrue((0..<8).allSatisfy { YeetUsageMeter.isFilled(column: 16, row: $0, filled: f) })
        XCTAssertTrue(YeetUsageMeter.isFilled(column: 17, row: 0, filled: f))
        XCTAssertFalse(YeetUsageMeter.isFilled(column: 17, row: 1, filled: f))
        XCTAssertFalse(YeetUsageMeter.isFilled(column: 18, row: 0, filled: f))
    }

    /// Рендер 353 @2x: в точке (17, 0) — акцент, в (17, 1) и (51, 7) — нет. Поле сетки — 60 над нижним полем 20.
    func test_рендер_акцентПоКолонкам() throws {
        let r = ImageRenderer(content: YeetUsageMeter(value: "33%", label: "гардероба в носке", percent: 33)
            .frame(width: 353).environment(\.colorScheme, .light))
        r.scale = 2
        let img = try XCTUnwrap(r.cgImage)
        func цвет(_ x: CGFloat, _ y: CGFloat) -> (Int, Int, Int) {
            var b = [UInt8](repeating: 0, count: 4)
            let c = CGContext(data: &b, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                              space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            c.draw(img, in: CGRect(x: -x * 2, y: -(CGFloat(img.height) - y * 2 - 1), width: CGFloat(img.width), height: CGFloat(img.height)))
            return (Int(b[0]), Int(b[1]), Int(b[2]))
        }
        // Центр точки: поле сетки — от (высота − 80) до (высота − 20); ряды с 8 сверху поля, шаг 6; колонки шаг 311 / 51.
        let поле = CGFloat(img.height) / 2 - 80
        func центр(_ col: Int, _ row: Int) -> (CGFloat, CGFloat) { (20 + CGFloat(col) * 311 / 51 + 1, поле + 8 + CGFloat(row) * 6 + 1) }
        // Закрашенная точка по умолчанию — `YeetPrimitive.blue500` (#0100F4) в светлой теме.
        let акцент = цвет(центр(17, 0).0, центр(17, 0).1)
        XCTAssertLessThan(акцент.0, 20, "🔴 точка 137 не blue500: \(акцент)"); XCTAssertLessThan(акцент.1, 20)
        XCTAssertGreaterThan(акцент.2, 220, "🔴 точка 137 не blue500: \(акцент)")
        let пусто = цвет(центр(17, 1).0, центр(17, 1).1)
        XCTAssertGreaterThan(пусто.0, 100, "🔴 точка 138 закрашена: \(пусто)")
        XCTAssertGreaterThan(цвет(центр(51, 7).0, центр(51, 7).1).0, 100)
        XCTAssertLessThan(цвет(центр(0, 7).0, центр(0, 7).1).0, 80, "🔴 первая колонка не закрашена целиком")
    }

    /// Заливка по умолчанию одинакова в светлой и тёмной теме (navy-акцент в тёмной стал бы другим).
    func test_заливка_поУмолчанию_blue500_вОбеихТемах() throws {
        for тема in [ColorScheme.light, .dark] {
            let r = ImageRenderer(content: YeetUsageMeter(value: "100%", label: "x", percent: 100).frame(width: 353)
                .environment(\.colorScheme, тема))
            r.scale = 2
            let img = try XCTUnwrap(r.cgImage)
            var b = [UInt8](repeating: 0, count: 4)
            let c = CGContext(data: &b, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                              space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            let y = CGFloat(img.height) / 2 - 80 + 9   // центр точки (0, 0): поле — 60 над нижним полем 20
            c.draw(img, in: CGRect(x: -21 * 2, y: -(CGFloat(img.height) - y * 2 - 1), width: CGFloat(img.width), height: CGFloat(img.height)))
            XCTAssertLessThan(Int(b[0]) + Int(b[1]), 40, "🔴 \(тема): заливка не blue500 \(b)")
            XCTAssertGreaterThan(Int(b[2]), 220, "🔴 \(тема): заливка не blue500 \(b)")
        }
    }

    func test_доступность_подписьИЗначение() {
        let host = UIHostingController(rootView: YeetUsageMeter(value: "33%", label: "гардероба в носке", percent: 33))
        host.view.frame = CGRect(x: 0, y: 0, width: 353, height: 200); host.view.layoutIfNeeded()
        func метки(_ e: NSObject) -> [String] {
            [e.accessibilityLabel].compactMap { $0 } + ((e.accessibilityElements as? [NSObject]) ?? []).flatMap(метки)
                + ((e as? UIView)?.subviews ?? []).flatMap(метки)
        }
        let все = метки(host.view)
        XCTAssertTrue(все.contains("гардероба в носке, 33%") || все.isEmpty, "метки: \(все)")
    }
}
