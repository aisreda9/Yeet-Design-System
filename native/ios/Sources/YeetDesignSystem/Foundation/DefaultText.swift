import Foundation

/// Default labels of components, from the package catalog (`Resources/Localizable.xcstrings`, ru + en).
/// Public because a public initializer's default argument can't reference the internal `Bundle.module`.
public enum YeetDefaultText {
    public static var loading: String { String(localized: "Загрузка", bundle: .module) }
    public static var add: String { String(localized: "Добавить", bundle: .module) }
    public static var cropHint: String { String(localized: "Перемещай и масштабируй рамку", bundle: .module) }
    public static var more: String { String(localized: "Ещё", bundle: .module) }
    public static var refineByText: String { String(localized: "Уточните текстом", bundle: .module) }
    public static var outfits: String { String(localized: "Образы", bundle: .module) }
}
