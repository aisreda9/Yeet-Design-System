import XCTest
import SwiftUI
import UIKit
import CryptoKit
@testable import YeetDesignSystem

/// Garderob I-0251: иллюстрация `art` не задаёт размер карточки. Иначе 180-точечная картинка растягивала половинную
/// карточку (≈172 на экране 393) до 180, и пара карточек вылезала за поля экрана (хаб Стилиста, «Стилист поможет»).
/// Где картинка помещается (широкая карточка), вид прежний побайтно: хэши PNG сняты на e8642d7 этим же рендером.
@MainActor
final class StylistPromptCardArtTests: XCTestCase {
    private func арт(_ сторона: CGFloat = 180) -> AnyView {
        AnyView(Color.blue.frame(width: сторона, height: сторона).offset(x: 14, y: 4))
    }

    private func хэш<V: View>(_ v: V, _ w: CGFloat, _ h: CGFloat) throws -> String {
        let r = ImageRenderer(content: v.frame(width: w, height: h).background(Color.white).environment(\.colorScheme, .light))
        r.scale = 2
        let png = try XCTUnwrap(r.uiImage?.pngData())
        return SHA256.hash(data: png).map { String(format: "%02x", $0) }.joined()
    }

    private func текущие() throws -> [String] {
        [
            try хэш(YeetStylistPromptCard(title: "Конструктор", description: "Образы по разным критериям", wide: true, art: арт()), 353, 172),
            try хэш(YeetStylistPromptCard(title: "Для поездок", description: "Стиль и лёгкость\nв любой поездке", wide: true, art: арт(150)), 353, 172),
            try хэш(YeetStylistPromptCard(title: "Оживи гардероб", description: "Новая жизнь старым вещам", soon: true), 172, 220),
            try хэш(YeetStylistPromptCard(title: "Удиви меня", description: "Рулетка образов"), 172, 220),
        ]
    }

    /// Сняты на e8642d7, iPhone 15 (iOS 17.5), масштаб 2: «Конструктор» и «Для поездок» с артом, «Скоро», без арта.
    static let эталон: [String] = [
        "9b7493818dc97721c064594f7c83983b7e0f541e05e92bd8461223b7610cf256",
        "9747d8ef859fb8f405a12c9fbd07e36378559c4e24cfab0e6e335fae398f631f",
        "93963f53437ac542fc10f40979925e9014f971abdf08cbfa1a7fbb79cd7ef05f",
        "a442c455337842149fb70d19cd07a5a4dc5b91d24346763bdf39de101aa1e65b",
    ]

    func test_гдеКартинкаПомещается_видПобайтноКакНаE8642d7() throws {
        let т = try текущие()
        XCTAssertEqual(т, Self.эталон)
    }

    /// Половинная карточка с артом 180 в ширине 172 — 172 (было 180: арт растягивал карточку).
    func test_артНеЗадаётШирину() {
        func ширина<V: View>(_ v: V, _ w: CGFloat) -> CGFloat {
            UIHostingController(rootView: v).sizeThatFits(in: CGSize(width: w, height: CGFloat.greatestFiniteMagnitude)).width
        }
        XCTAssertEqual(ширина(YeetStylistPromptCard(title: "Удиви меня", description: "Рулетка образов", art: арт()), 172), 172,
                       "🔴 картинка растянула карточку")
        XCTAssertEqual(ширина(HStack(spacing: 8) {
            YeetStylistPromptCard(title: "Удиви меня", art: арт())
            YeetStylistPromptCard(title: "С чем носить", art: арт())
        }, 353), 353, "🔴 пара карточек с артом шире ряда")
    }
}
