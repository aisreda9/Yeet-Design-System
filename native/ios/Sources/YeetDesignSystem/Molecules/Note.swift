import SwiftUI

/// Заметка: текст Body на подложке `bgSubtle`, радиус 20, поля 20, во всю ширину (React: `Note`, Figma note `1187:20746`).
/// Текст переносится по строкам.
public struct YeetNote: View {
    private let text: String

    public init(text: String) { self.text = text }

    public var body: some View {
        Text(text)
            .yeetText(YeetType.body)
            .foregroundStyle(YeetColor.textPrimary)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(YeetSpace.s20)
            .background(YeetColor.bgSubtle, in: RoundedRectangle(cornerRadius: YeetRadius.lg, style: .continuous))
    }
}
