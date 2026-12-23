import XCTest
@testable import YeetDesignSystem

/// Garderob I-0341: the package catalog (`Resources/Localizable.xcstrings`) carries ru (source, byte for byte as the
/// literals were before) and en. Strings are resolved from the package bundle, not from the host app.
final class LocalizationTests: XCTestCase {
    private func lproj(_ language: String) throws -> Bundle {
        let path = try XCTUnwrap(Bundle.module.path(forResource: language, ofType: "lproj"), "no \(language).lproj in the package bundle")
        return try XCTUnwrap(Bundle(path: path))
    }

    private func catalog() throws -> [String: [String: String]] {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/YeetDesignSystem/Resources/Localizable.xcstrings")
        let json = try JSONSerialization.jsonObject(with: Data(contentsOf: url)) as! [String: Any]
        XCTAssertEqual(json["sourceLanguage"] as? String, "ru")
        var out: [String: [String: String]] = [:]
        for (key, entry) in json["strings"] as! [String: [String: Any]] {
            let locs = entry["localizations"] as? [String: [String: [String: String]]] ?? [:]
            out[key] = locs.compactMapValues { $0["stringUnit"]?["value"] }
        }
        return out
    }

    /// Every key: ru equals the key (the former literal), en is filled, has no Cyrillic, keeps the format specifiers.
    func test_catalog_ruIsKey_enFilled() throws {
        let c = try catalog()
        XCTAssertEqual(c.count, 68)
        let spec = try NSRegularExpression(pattern: "%(?:\\d+\\$)?(?:lld|@|%)")
        func specs(_ s: String) -> [String] {
            spec.matches(in: s, range: NSRange(s.startIndex..., in: s)).map { String(s[Range($0.range, in: s)!]) }.sorted()
        }
        for (key, v) in c {
            XCTAssertEqual(v["ru"], key, "ru of \(key)")
            let en = try XCTUnwrap(v["en"], "no en for \(key)")
            XCTAssertFalse(en.isEmpty, key)
            XCTAssertNil(en.range(of: "[А-Яа-яЁё]", options: .regularExpression), "Cyrillic in en of \(key)")
            XCTAssertEqual(specs(en), specs(key), "specifiers of \(key)")
            XCTAssertEqual(en.filter { $0 == "\n" }.count, key.filter { $0 == "\n" }.count, "line breaks of \(key)")
        }
    }

    /// The built bundle resolves both languages from the package (literals, not computed).
    func test_bundle_resolvesRuAndEn() throws {
        let ru = try lproj("ru"), en = try lproj("en")
        let cases: [(String, String, String)] = [
            ("Назад", "Назад", "Back"),
            ("Загрузка", "Загрузка", "Loading"),
            ("Основная навигация", "Основная навигация", "Main navigation"),
            ("Сделать\nфото", "Сделать\nфото", "Take\nphoto"),
            ("Образ %lld из %lld", "Образ %lld из %lld", "Outfit %lld of %lld"),
            ("%lld × %lld %% фото", "%lld × %lld %% фото", "%lld × %lld%% of the photo"),
        ]
        for (key, r, e) in cases {
            XCTAssertEqual(ru.localizedString(forKey: key, value: "∅", table: nil), r, key)
            XCTAssertEqual(en.localizedString(forKey: key, value: "∅", table: nil), e, key)
        }
        XCTAssertEqual(String(format: en.localizedString(forKey: "Образ %lld из %lld", value: nil, table: nil), 2, 5), "Outfit 2 of 5")
        XCTAssertEqual(String(format: ru.localizedString(forKey: "%lld × %lld %% фото", value: nil, table: nil), 40, 60), "40 × 60 % фото")
    }

    /// Components read the package catalog: the public value equals the lookup in the package bundle
    /// for the device language (any of ru/en), never the raw key of another language.
    func test_components_readPackageCatalog() throws {
        let lang = Bundle.module.preferredLocalizations.first ?? "ru"
        let b = try lproj(lang == "en" ? "en" : "ru")
        XCTAssertEqual(YeetDefaultText.loading, b.localizedString(forKey: "Загрузка", value: nil, table: nil))
        XCTAssertEqual(YeetDefaultText.outfits, b.localizedString(forKey: "Образы", value: nil, table: nil))
        XCTAssertEqual(YeetTab.wardrobe.label, b.localizedString(forKey: "Гардероб", value: nil, table: nil))
        XCTAssertEqual(YeetGarment.dress.title, b.localizedString(forKey: "Платье", value: nil, table: nil))
        XCTAssertEqual(Set(Bundle.module.localizations), ["ru", "en"])
    }
}
