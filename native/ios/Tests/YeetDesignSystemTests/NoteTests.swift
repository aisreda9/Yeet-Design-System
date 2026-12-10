import XCTest
import SwiftUI
import UIKit
@testable import YeetDesignSystem

/// Garderob I-0236: `YeetNote` — Body на подложке, поля 20, во всю ширину, текст переносится.
@MainActor
final class NoteTests: XCTestCase {
    private func размер(_ text: String, ширина: CGFloat) -> CGSize {
        UIHostingController(rootView: YeetNote(text: text)).sizeThatFits(in: CGSize(width: ширина, height: .greatestFiniteMagnitude))
    }

    /// Одна строка: 20 + 20 + 20 = 60, ширина — вся предложенная.
    func test_однаСтрока_60_воВсюШирину() {
        let s = размер("Коротко", ширина: 353)
        XCTAssertEqual(s.height, 60, accuracy: 0.5)
        XCTAssertEqual(s.width, 353, accuracy: 0.5)
    }

    /// Длинный текст переносится: высота растёт строками по 20, ширина не выходит за предложенную.
    func test_длинныйТекст_переносится() {
        let длинный = String(repeating: "Носишь меньше половины гардероба — попробуй собрать образ из давних вещей. ", count: 3)
        let s = размер(длинный, ширина: 353)
        XCTAssertEqual(s.width, 353, accuracy: 0.5)
        XCTAssertGreaterThanOrEqual(s.height, 100, "🔴 текст не перенёсся")
        XCTAssertEqual((s.height - 40).truncatingRemainder(dividingBy: 20), 0, accuracy: 0.5, "строки Body по 20")
    }
}
