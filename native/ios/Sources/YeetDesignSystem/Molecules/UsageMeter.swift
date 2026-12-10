import SwiftUI

/// Доля используемого гардероба (React: `UsageMeter`, Figma usage-meter `1018:5100`): значение H1, подпись Caption и
/// точечная сетка 52 × 8, закрашенная акцентом. Профиль / Аналитика, главная «Твой гардероб».
/// Сетка: точка 2, шаг по рядам 6 (8 рядов = 44, по центру поля 60), колонки — space-between по ширине.
/// Закраска — по колонкам слева направо (все 8 рядов колонки, затем следующая), `round(416 × percent / 100)` точек,
/// цветом `fill` — по умолчанию ярко-синий `YeetPrimitive.blue500`, как сетка Профиля (Garderob P-0105, I-0237).
/// ⚠️ React закрашивает ЦЕЛЫЕ колонки (`ceil(percent × 52 / 100)`); здесь — поточечно по Figma (Garderob I-0236).
/// Для VoiceOver — один элемент «подпись, значение».
public struct YeetUsageMeter: View {
    public static let columns = 52
    public static let rows = 8
    /// Высота поля сетки и отступ над ним (Figma).
    static let fieldHeight: CGFloat = 60
    static let fieldTop: CGFloat = 14
    static let dot: CGFloat = 2
    static let rowStep: CGFloat = 6

    private let value: String
    private let label: String
    private let percent: Double
    private let fill: Color

    public init(value: String, label: String, percent: Double, fill: Color = YeetPrimitive.blue500) {
        self.value = value
        self.label = label
        self.percent = percent
        self.fill = fill
    }

    /// Сколько точек закрашено: 0…416; NaN и выход за 0…100 — к краю.
    public static func filledCount(percent: Double) -> Int {
        let p = percent.isFinite ? min(100, max(0, percent)) : 0
        return Int((Double(columns * rows) * p / 100).rounded())
    }

    /// Закрашена ли точка: порядковый номер по колонкам `column × rows + row` меньше числа закрашенных.
    public static func isFilled(column: Int, row: Int, filled: Int) -> Bool { column * rows + row < filled }

    public var body: some View {
        VStack(alignment: .leading, spacing: YeetSpace.s4) {
            Text(value)
                .yeetText(YeetType.h1)
                .foregroundStyle(YeetColor.textPrimary)
            Text(label)
                .yeetText(YeetType.caption)
                .foregroundStyle(YeetColor.textSecondary)
            dots
                .frame(height: Self.fieldHeight)
                .padding(.top, Self.fieldTop)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, YeetSpace.s16)
        .padding([.horizontal, .bottom], YeetSpace.s20)
        .background(YeetColor.bgSubtle, in: RoundedRectangle(cornerRadius: YeetRadius.lg, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label), \(value)")
    }

    private var dots: some View {
        let filled = Self.filledCount(percent: percent)
        return Canvas { context, size in
            let stepX = (size.width - Self.dot) / CGFloat(Self.columns - 1)
            let top = (size.height - Self.rowStep * CGFloat(Self.rows - 1) - Self.dot) / 2
            var on = Path(), off = Path()
            for column in 0..<Self.columns {
                for row in 0..<Self.rows {
                    let rect = CGRect(x: CGFloat(column) * stepX, y: top + CGFloat(row) * Self.rowStep, width: Self.dot, height: Self.dot)
                    if Self.isFilled(column: column, row: row, filled: filled) { on.addEllipse(in: rect) } else { off.addEllipse(in: rect) }
                }
            }
            context.fill(off, with: .color(YeetColor.patternDot))
            context.fill(on, with: .color(fill))
        }
        .accessibilityHidden(true)
    }
}
