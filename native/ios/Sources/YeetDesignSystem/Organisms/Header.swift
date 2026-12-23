import SwiftUI

/// Кнопка-иконка в шапке (React: `Action` в `HeaderProps`).
public struct YeetHeaderAction {
    public var icon: YeetIconName
    public var label: String
    public var onClick: (() -> Void)?

    public init(icon: YeetIconName, label: String, onClick: (() -> Void)? = nil) {
        self.icon = icon
        self.label = label
        self.onClick = onClick
    }
}

/// Текстовое действие: вторая строка H1 акцентом (`accent`) или серая кнопка Tertiary справа (`textAction`).
public struct YeetHeaderTextAction {
    public var label: String
    public var onClick: (() -> Void)?
    /// Цвет акцентной строки `large` (Garderob P-0134). `nil` — `textAccent`, как в макете.
    public var color: Color?

    public init(label: String, color: Color? = nil, onClick: (() -> Void)? = nil) {
        self.label = label
        self.color = color
        self.onClick = onClick
    }
}

/// Тип шапки и его свойства (React: дискриминированный `HeaderProps`, prop `type`).
///
/// | type | Где |
/// |---|---|
/// | `large` | Корневые вкладки: Гардероб, Стилист, Профиль, Поиск |
/// | `bar` | Новая вещь, Архив, Корзина, детали вещи и образа, создание образа |
/// | `back` | Вход, восстановление пароля, онбординг |
/// | `search` | Поиск, результаты, поиск по гардеробу |
public enum YeetHeaderType {
    /// `accent` — вторая строка H1 акцентом с раскрывашкой: «на каждый день ⌃» (выбор повода на главной).
    case large(title: String, subtitle: String? = nil, accent: YeetHeaderTextAction? = nil, action: YeetHeaderAction? = nil)
    /// `title` — простым текстом по центру (Настройки); `titleChip` — пилюля, `titleChipSub` — её вторая строка («8-13 сент · 5 ночей»);
    /// `center` — свой центр (шаги создания образа: `YeetSegmentControl` S с иконками).
    case bar(title: String? = nil, titleChip: String? = nil, titleChipSub: String? = nil, center: AnyView? = nil, onBack: (() -> Void)? = nil, actions: [YeetHeaderAction] = [])
    /// `onBack: nil` — без «‹» (ряд 48 и `textAction` справа остаются).
    case back(title: String, onBack: (() -> Void)? = nil, textAction: YeetHeaderTextAction? = nil)
    /// `onSubmit` — клавиша «Найти» на клавиатуре; `onPhotoSearch` — кнопка «Поиск по фото» справа;
    /// `onFilterToggle` — нажатие на фильтр, приходит `id` чипса (`value` или `label`), как `onToggle` у `YeetChipGroup`.
    /// В React у `Header` таких колбэков пока нет (#15); без них шапка ведёт себя как раньше.
    case search(query: Binding<String>, placeholder: String = YeetDefaultText.refineByText, onBack: (() -> Void)? = nil, filters: [YeetChip] = [],
                onSubmit: (() -> Void)? = nil, onPhotoSearch: (() -> Void)? = nil, onFilterToggle: ((String) -> Void)? = nil)
}

/// Закреплённая шапка экрана (React: `Header`): сплошная подложка `bgCanvas` и полоса затухания 24 снизу —
/// контент скроллится под шапку и плавно гаснет. Статус-бар — системный (в React он только для макетов).
public struct YeetHeader: View {
    private let type: YeetHeaderType

    public init(type: YeetHeaderType) {
        self.type = type
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: YeetSpace.s8) {
            content
        }
        .padding(.top, YeetSpace.s8)
        .padding(.horizontal, YeetSpace.screenGutter)
        .padding(.bottom, bottomPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .foregroundStyle(YeetColor.textPrimary)
        .background(YeetColor.bgCanvas)
        .overlay(alignment: .bottom) {
            LinearGradient(colors: [YeetColor.bgCanvas, YeetColor.bgCanvas.opacity(0)], startPoint: .top, endPoint: .bottom)
                .frame(height: 24)
                .offset(y: 24)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
        .zIndex(1)
    }

    /// Текстовое действие `back` справа — серая Tertiary M 48 («Пропустить» онбординга, кадр `1173:21880`; было ghost).
    static let textActionVariant: YeetButtonStyle = .tertiary

    private var bottomPadding: CGFloat {
        if case .back = type { return YeetSpace.s4 }
        return 0
    }

    @ViewBuilder
    private var content: some View {
        switch type {
        case let .large(title, subtitle, accent, action):
            large(title: title, subtitle: subtitle, accent: accent, action: action)
        case let .bar(title, titleChip, titleChipSub, center, onBack, actions):
            bar(title: title, titleChip: titleChip, titleChipSub: titleChipSub, center: center, onBack: onBack, actions: actions)
        case let .back(title, onBack, textAction):
            back(title: title, onBack: onBack, textAction: textAction)
        case let .search(query, placeholder, onBack, filters, onSubmit, onPhotoSearch, onFilterToggle):
            search(query: query, placeholder: placeholder, onBack: onBack, filters: filters,
                   onSubmit: onSubmit, onPhotoSearch: onPhotoSearch, onFilterToggle: onFilterToggle)
        }
    }

    // MARK: large

    @ViewBuilder
    private func large(title: String, subtitle: String?, accent: YeetHeaderTextAction?, action: YeetHeaderAction?) -> some View {
        HStack(spacing: YeetSpace.s8) {
            Text(title)
                .yeetText(YeetType.h1)
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let action {
                YeetIconButton(icon: action.icon, label: action.label) { action.onClick?() }
            }
        }
        .frame(minHeight: action == nil ? 36 : 48)
        if let accent {
            Button { accent.onClick?() } label: {
                HStack(spacing: YeetSpace.s8) {
                    Text(accent.label).yeetText(YeetType.h1).multilineTextAlignment(.leading)
                    YeetIcon(name: .chevronUpDown, size: 20)
                }
                .foregroundStyle(accent.color ?? YeetColor.textAccent)
                .contentShape(Rectangle())
            }
            .buttonStyle(YeetPressStyle())
            .yeetHitArea(height: YeetType.h1.lineHeight)
            .padding(.top, -YeetSpace.s8)
        }
        if let subtitle {
            Text(subtitle)
                .yeetText(YeetType.body)
                .foregroundStyle(YeetColor.textSecondary)
                .padding(.vertical, YeetSpace.s4)
        }
    }

    // MARK: bar

    private func bar(title: String?, titleChip: String?, titleChipSub: String?, center: AnyView?, onBack: (() -> Void)?, actions: [YeetHeaderAction]) -> some View {
        HStack(spacing: YeetSpace.s8) {
            YeetIconButton(icon: .chevronLeft, label: String(localized: "Назад", bundle: .module)) { onBack?() }
                .frame(maxWidth: .infinity, alignment: .leading)
            barCenter(title: title, titleChip: titleChip, titleChipSub: titleChipSub, center: center)
                .layoutPriority(1)
            HStack(spacing: YeetSpace.s8) {
                ForEach(Array(actions.enumerated()), id: \.offset) { _, action in
                    YeetIconButton(icon: action.icon, label: action.label) { action.onClick?() }
                }
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .frame(minHeight: 48)
    }

    @ViewBuilder
    private func barCenter(title: String?, titleChip: String?, titleChipSub: String?, center: AnyView?) -> some View {
        if let center {
            center
        } else if let titleChip {
            Group {
                if let titleChipSub {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(titleChip).yeetText(YeetType.body)
                        Text(titleChipSub).yeetText(YeetType.caption).foregroundStyle(YeetColor.textSecondary)
                    }
                } else {
                    Text(titleChip).yeetText(YeetType.body)
                }
            }
            .lineLimit(1)
            .padding(.horizontal, YeetSpace.s20)
            .frame(minHeight: 48)
            .background(Capsule().fill(YeetComponent.buttonTertiaryBg))
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
        } else if let title {
            Text(title)
                .yeetText(YeetType.body)
                .lineLimit(1)
                .truncationMode(.tail)
                .accessibilityAddTraits(.isHeader)
        }
    }

    // MARK: back

    @ViewBuilder
    private func back(title: String, onBack: (() -> Void)?, textAction: YeetHeaderTextAction?) -> some View {
        HStack(spacing: YeetSpace.s8) {
            // Без `onBack` «‹» нет (Garderob P-0030.84.1: «Первый образ» — вещь уже на сервере, назад вести нельзя);
            // ряд 48 и действие справа остаются.
            if let onBack {
                YeetIconButton(icon: .chevronLeft, label: String(localized: "Назад", bundle: .module)) { onBack() }
            }
            Spacer(minLength: 0)
            if let textAction {
                YeetButton(textAction.label, variant: Self.textActionVariant, size: .m) { textAction.onClick?() }
            }
        }
        .frame(minHeight: 48)
        Text(title)
            .yeetText(YeetType.h1)
            .accessibilityAddTraits(.isHeader)
            .padding(.top, YeetSpace.s12)
    }

    // MARK: search

    @ViewBuilder
    private func search(
        query: Binding<String>,
        placeholder: String,
        onBack: (() -> Void)?,
        filters: [YeetChip],
        onSubmit: (() -> Void)?,
        onPhotoSearch: (() -> Void)?,
        onFilterToggle: ((String) -> Void)?
    ) -> some View {
        YeetInputBar(
            placeholder: placeholder,
            value: query,
            fieldIcon: .search,
            leading: YeetBarAction(icon: .chevronLeft, label: String(localized: "Назад", bundle: .module), onClick: onBack),
            trailing: YeetBarAction(icon: .imageAdd, label: String(localized: "Поиск по фото", bundle: .module), onClick: onPhotoSearch)
        )
        .submitting(onSubmit)
        if !filters.isEmpty {
            // флоу: фильтры на 20 ниже поля
            YeetChipGroup(
                chips: filters.map { YeetChip(label: $0.label, value: $0.value, selected: $0.selected, colorDot: $0.colorDot, dropdown: true) },
                onToggle: onFilterToggle
            )
                .padding(.top, YeetSpace.s12)
        }
    }
}

#if DEBUG
#Preview("Header") {
    ScrollView {
        VStack(spacing: 32) {
            YeetHeader(type: .large(title: "Гардероб", action: YeetHeaderAction(icon: .search, label: "Поиск")))
            YeetHeader(type: .large(title: "Образы", subtitle: "Сегодня +18°, солнечно", accent: YeetHeaderTextAction(label: "на каждый день")))
            YeetHeader(type: .bar(titleChip: "Архив вещей", actions: [YeetHeaderAction(icon: .more, label: "Ещё")]))
            // Стилист: результат «Удиви меня» / «С чем носить» (`1176:20319`, `1176:20595`) — «‹», чип, «(i)»
            YeetHeader(type: .bar(titleChip: "Удиви меня", onBack: {}, actions: [YeetHeaderAction(icon: .info, label: "Об этом инструменте")]))
            YeetHeader(type: .bar(titleChip: "Тбилиси", titleChipSub: "8-13 сент · 5 ночей"))
            YeetHeader(type: .bar(title: "Настройки"))
            YeetHeader(type: .back(title: "Вход", onBack: {}, textAction: YeetHeaderTextAction(label: "Пропустить")))
            YeetHeader(type: .back(title: "Пример образа", textAction: YeetHeaderTextAction(label: "Пропустить")))
            YeetHeader(type: .search(query: .constant("Белая рубашка"), filters: [YeetChip(label: "Цена"), YeetChip(label: "Размер")]))
            YeetHeader(type: .search(
                query: .constant(""),
                placeholder: "Найти в гардеробе",
                filters: [YeetChip(label: "Категория", value: "category"), YeetChip(label: "Сезон", value: "season", selected: true)],
                onSubmit: {},
                onPhotoSearch: {},
                onFilterToggle: { _ in }
            ))
        }
    }
    .background(YeetColor.bgCanvas)
}
#endif
