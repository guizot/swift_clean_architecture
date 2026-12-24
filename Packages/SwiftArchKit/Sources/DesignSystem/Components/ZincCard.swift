import SwiftUI

/// Standard Zinc bordered card container (`16pt` corner radius, `1pt` border, `surface` fill).
public struct ZincCard<Content: View>: View {
    @Environment(\.appTheme) private var theme

    private let padding: CGFloat?
    private let cornerRadius: CGFloat?
    private let backgroundColor: Color?
    private let content: Content

    public init(
        padding: CGFloat? = nil,
        cornerRadius: CGFloat? = nil,
        backgroundColor: Color? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.padding = padding
        self.cornerRadius = cornerRadius
        self.backgroundColor = backgroundColor
        self.content = content()
    }

    public var body: some View {
        let resolvedRadius = cornerRadius ?? theme.cardRadius
        let resolvedPadding = padding ?? theme.settingsCardPadding
        let shape = RoundedRectangle(cornerRadius: resolvedRadius, style: .continuous)

        content
            .padding(resolvedPadding)
            .background(backgroundColor ?? theme.colors.surface, in: shape)
            .overlay {
                shape.strokeBorder(theme.colors.border, lineWidth: theme.metrics.borderWidth)
            }
    }
}
