import XCTest
import SwiftUI
@testable import YeetDesignSystem

/// Garderob I-0231: тон плашки погоды. Умолчание — прежние цвета и тень 196a1f0.
final class WeatherBarToneTests: XCTestCase {
    func test_умолчание_тонDefault_прежниеЦветаИТень() {
        let bar = YeetWeatherBar(.calm(text: "Ясно", icon: .sunny, temperature: "20°"))
        XCTAssertEqual(bar.tone, .default)
        let t = YeetWeatherBarTone.default
        XCTAssertEqual(t.фон, YeetColor.bgElevated)
        XCTAssertEqual(t.текст, YeetColor.textPrimary)
        XCTAssertEqual(t.вторичный, YeetColor.textSecondary)
        XCTAssertEqual(t.кругКрестика, YeetColor.bgInverse)
        XCTAssertEqual(t.знакКрестика, YeetColor.textInverse)
        XCTAssertTrue(t.тень)
    }

    func test_inverse_чёрныйФон_инверсныйТекст_безТени() {
        let t = YeetWeatherBarTone.inverse
        XCTAssertEqual(t.фон, YeetColor.bgInverse)
        XCTAssertEqual(t.текст, YeetColor.textInverse)
        XCTAssertEqual(t.вторичный, YeetColor.textInverseSecondary)
        XCTAssertFalse(t.тень)
        XCTAssertEqual(YeetWeatherBar(.calm(text: "Ясно", icon: .sunny, temperature: "20°"), tone: .inverse).tone, .inverse)
    }
}
