import SwiftUI

/// Вкладка основной навигации (React: тип `Tab`).
public enum YeetTab: String, CaseIterable, Identifiable {
    case today, search, wardrobe, stylist, profile

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .today: return String(localized: "Сегодня", bundle: .module)
        case .search: return String(localized: "Поиск", bundle: .module)
        case .wardrobe: return String(localized: "Гардероб", bundle: .module)
        case .stylist: return String(localized: "Стилист", bundle: .module)
        case .profile: return String(localized: "Профиль", bundle: .module)
        }
    }

    /// Иконка вкладки; у «Профиля» — буква аккаунта в кружке.
    public var icon: YeetIconName? {
        switch self {
        case .today: return .home
        case .search: return .searchByImage
        case .wardrobe: return .wardrobe
        case .stylist: return .ai
        case .profile: return nil
        }
    }
}

/// Плавающий таб-бар (React: `TabBar`): 5 вкладок-иконок, под активной — пилюля `bgSubtle`, которая переезжает
/// на пружине `YeetMotion.nav`. Неактивные иконки серые. React `active` + `onChange` → `Binding`.
///
/// Повторный тап по активной вкладке выбор не меняет и приходит в `onReselect` (Garderob P-0030.55): приложение делает
/// то, что делала системная `TabView`, — стек вкладки к корню, у корня список наверх.
public struct YeetTabBar: View {
    @Binding private var active: YeetTab
    private let initial: String
    private let onReselect: ((YeetTab) -> Void)?
    @Namespace private var pill
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// - Parameters:
    ///   - initial: буква аккаунта на вкладке «Профиль».
    ///   - onReselect: тап по уже активной вкладке; `nil` — такой тап ничего не делает (как было).
    ///   - background: заливка капсулы; по умолчанию `tabBarBg`, как было (Garderob I-0255: `.ultraThinMaterial`).
    public init(active: Binding<YeetTab>, initial: String = "С", background: AnyShapeStyle = AnyShapeStyle(YeetComponent.tabBarBg),
                onReselect: ((YeetTab) -> Void)? = nil) {
        self._active = active
        self.initial = initial
        self.background = background
        self.onReselect = onReselect
    }
    private let background: AnyShapeStyle

    public var body: some View {
        HStack(spacing: 3) {
            ForEach(YeetTab.allCases) { tab in
                tabButton(tab)
            }
        }
        .padding(YeetSpace.s4)
        .frame(height: 56)
        .frame(maxWidth: .infinity)
        .background(Capsule().fill(background))
        .yeetFloatingShadow()
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(String(localized: "Основная навигация", bundle: .module)))
    }

    private func tabButton(_ tab: YeetTab) -> some View {
        let isActive = tab == active
        return Button {
            guard !isActive else { onReselect?(tab); return }
            YeetHaptic.select()
            withAnimation(reduceMotion ? nil : YeetMotion.nav) { active = tab }
        } label: {
            Group {
                if let icon = tab.icon {
                    YeetIcon(name: icon)
                } else {
                    // флоу: кружок 20 с обводкой 1.3 и буквой Roboto Slab 14 (стиль Initial, 500)
                    Text(initial)
                        .font(YeetTextStyle(family: YeetFonts.display, size: 14, lineHeight: 20, tracking: 0, weight: 500, textStyle: .body).fixedFont)
                        .frame(width: 20, height: 20)
                        .overlay(Circle().strokeBorder(lineWidth: 1.3))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .foregroundStyle(isActive ? YeetColor.textPrimary : YeetColor.textSecondary)
            .background {
                if isActive {
                    Capsule()
                        .fill(YeetColor.bgSubtle)
                        .matchedGeometryEffect(id: "tab", in: pill)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(YeetPressStyle())
        .accessibilityLabel(Text(tab.label))
        .accessibilityAddTraits(isActive ? [.isSelected] : [])
    }
}

/// Нижняя навигация (React: `BottomNav`): TabBar (+ FAB «+» на экранах с добавлением) на подложке с затуханием сверху.
/// При появлении FAB таб-бар сжимается и уступает место кнопке — `YeetMotion.nav` (quick).
/// Ставить через `.safeAreaInset(edge: .bottom) { YeetBottomNav(...) }`.
public struct YeetBottomNav: View {
    @Binding private var active: YeetTab
    private let fab: Bool
    private let onFab: (() -> Void)?
    private let initial: String
    private let topFade: Bool
    private let backdrop: Bool
    private let barBackground: AnyShapeStyle
    private let onReselect: ((YeetTab) -> Void)?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Height of the fade band above the bar (iOS only: the React `.y-bottom-nav` has a solid background, no fade).
    public static let fadeHeight: CGFloat = 40

    /// - Parameters:
    ///   - fab: «+» справа (Гардероб, Вишлист).
    ///   - topFade: fade band of `fadeHeight` above the bar, from clear to `bgCanvas` (default, as before). `false` —
    ///     no band: the solid `bgCanvas` starts at the top of the bar, as in React (Garderob I-0245).
    ///   - backdrop: сплошная подложка `bgCanvas` на всю ширину до края экрана (как было). `false` — капсула парит над
    ///     контентом, прокрутка видна под ней и по бокам (Garderob I-0255).
    ///   - barBackground: заливка капсулы (`YeetTabBar.background`).
    ///   - onReselect: тап по уже активной вкладке (см. `YeetTabBar`).
    public init(active: Binding<YeetTab>, fab: Bool = false, onFab: (() -> Void)? = nil, initial: String = "С",
                topFade: Bool = true, backdrop: Bool = true,
                barBackground: AnyShapeStyle = AnyShapeStyle(YeetComponent.tabBarBg), onReselect: ((YeetTab) -> Void)? = nil) {
        self._active = active
        self.fab = fab
        self.onFab = onFab
        self.initial = initial
        self.topFade = topFade
        self.backdrop = backdrop
        self.barBackground = barBackground
        self.onReselect = onReselect
    }

    public var body: some View {
        HStack(spacing: 7) {
            YeetTabBar(active: $active, initial: initial, background: barBackground, onReselect: onReselect)
            if fab {
                YeetIconButton(icon: .plus, label: String(localized: "Добавить", bundle: .module), variant: .primary, size: .xl, floating: true) { onFab?() }
                    .transition(.scale(scale: 0.4).combined(with: .opacity))
            }
        }
        .padding(.horizontal, YeetSpace.screenGutter)
        // 20 от края экрана, а не над безопасной зоной (`YeetBottomEdge`).
        .yeetBottomEdgePadding()
        .animation(reduceMotion ? nil : YeetMotion.nav, value: fab)
        .background(alignment: .top) {
            if backdrop { VStack(spacing: 0) {
                if topFade {
                    LinearGradient(colors: [YeetColor.bgCanvas.opacity(0), YeetColor.bgCanvas], startPoint: .top, endPoint: .bottom)
                        .frame(height: Self.fadeHeight)
                }
                YeetColor.bgCanvas
            }
            .padding(.top, topFade ? -Self.fadeHeight : 0)
            .ignoresSafeArea(edges: .bottom)
            .allowsHitTesting(false)
            .accessibilityHidden(true) }
        }
    }
}

#if DEBUG
private struct BottomNavPreview: View {
    @State private var tab: YeetTab = .wardrobe

    var body: some View {
        VStack {
            Spacer()
            YeetTabBar(active: $tab).padding(.horizontal, 20)
            YeetBottomNav(active: $tab, fab: tab == .wardrobe)
        }
        .background(YeetColor.bgCanvas)
    }
}

#Preview("TabBar / BottomNav · Light") { BottomNavPreview().preferredColorScheme(.light) }
#Preview("TabBar / BottomNav · Dark") { BottomNavPreview().preferredColorScheme(.dark) }
#endif
