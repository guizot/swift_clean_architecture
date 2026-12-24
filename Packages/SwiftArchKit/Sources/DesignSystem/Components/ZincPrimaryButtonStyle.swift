import SwiftUI

/// Primary filled Zinc button style (`12pt` radius, `14pt` vertical padding, `primary`/`onPrimary`).
public struct ZincPrimaryButtonStyle: ButtonStyle {
    @Environment(\.appTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    private let isFullWidth: Bool
    private let verticalPadding: CGFloat
    private let horizontalPadding: CGFloat

    public init(
        isFullWidth: Bool = false,
        verticalPadding: CGFloat = 14,
        horizontalPadding: CGFloat = 20
    ) {
        self.isFullWidth = isFullWidth
        self.verticalPadding = verticalPadding
        self.horizontalPadding = horizontalPadding
    }

    public func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: theme.buttonRadius, style: .continuous)

        configuration.label
            .font(theme.font(size: 16, weight: .semibold))
            .foregroundStyle(theme.colors.onPrimary)
            .padding(.vertical, verticalPadding)
            .padding(.horizontal, horizontalPadding)
            .frame(maxWidth: isFullWidth ? .infinity : nil)
            .background(theme.colors.primary, in: shape)
            .opacity(isEnabled ? (configuration.isPressed ? 0.88 : 1.0) : 0.5)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == ZincPrimaryButtonStyle {
    public static var zincPrimary: ZincPrimaryButtonStyle {
        ZincPrimaryButtonStyle()
    }

    public static func zincPrimary(
        fullWidth: Bool,
        verticalPadding: CGFloat = 14,
        horizontalPadding: CGFloat = 20
    ) -> ZincPrimaryButtonStyle {
        ZincPrimaryButtonStyle(
            isFullWidth: fullWidth,
            verticalPadding: verticalPadding,
            horizontalPadding: horizontalPadding
        )
    }
}
