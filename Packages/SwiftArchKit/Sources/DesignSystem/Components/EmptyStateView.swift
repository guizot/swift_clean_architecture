import SwiftUI

/// Centered empty-state view with SF Symbol icon, bold title, and secondary subtitle.
public struct EmptyStateView: View {
    @Environment(\.appTheme) private var theme

    private let systemImage: String
    private let title: String
    private let subtitle: String

    public init(
        systemImage: String,
        title: String,
        subtitle: String
    ) {
        self.systemImage = systemImage
        self.title = title
        self.subtitle = subtitle
    }

    public var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(theme.colors.surfaceSubtle)
                    .frame(width: 64, height: 64)

                Image(systemName: systemImage)
                    .font(.system(size: 26, weight: .medium))
                    .foregroundStyle(theme.colors.textSecondary)
            }
            .accessibilityHidden(true)

            VStack(spacing: 6) {
                Text(title)
                    .font(theme.font(size: 18, weight: .bold))
                    .foregroundStyle(theme.colors.textPrimary)
                    .multilineTextAlignment(.center)

                Text(subtitle)
                    .font(theme.subtitleFont)
                    .foregroundStyle(theme.colors.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
