import SwiftUI

/// Error state component supporting both full-screen centered cards and compact pagination footers.
public struct ErrorStateView: View {
    @Environment(\.appTheme) private var theme

    private let title: String
    private let message: String
    private let isCompact: Bool
    private let retryTitle: String
    private let onRetry: () -> Void

    public init(
        title: String = "Something went wrong",
        message: String,
        isCompact: Bool = false,
        retryTitle: String = "Retry",
        onRetry: @escaping () -> Void
    ) {
        self.title = title
        self.message = message
        self.isCompact = isCompact
        self.retryTitle = retryTitle
        self.onRetry = onRetry
    }

    public var body: some View {
        if isCompact {
            compactCard
        } else {
            fullScreenCard
        }
    }

    private var fullScreenCard: some View {
        VStack {
            ZincCard(padding: 20) {
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(theme.colors.errorContainer)
                            .frame(width: 56, height: 56)

                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundStyle(theme.colors.error)
                    }
                    .accessibilityHidden(true)

                    VStack(spacing: 6) {
                        Text(title)
                            .font(theme.font(size: 18, weight: .bold))
                            .foregroundStyle(theme.colors.textPrimary)
                            .multilineTextAlignment(.center)

                        Text(message)
                            .font(theme.subtitleFont)
                            .foregroundStyle(theme.colors.textSecondary)
                            .multilineTextAlignment(.center)
                    }

                    Button(retryTitle, action: onRetry)
                        .buttonStyle(.zincPrimary(fullWidth: true))
                }
                .frame(maxWidth: .infinity)
            }
            .frame(maxWidth: 400)
        }
        .padding(.horizontal, theme.listHorizontalPadding)
        .padding(.vertical, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var compactCard: some View {
        ZincCard(padding: theme.cardPadding) {
            HStack(spacing: 12) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(theme.colors.error)
                    .accessibilityHidden(true)

                Text(message)
                    .font(theme.cardSubtitleFont)
                    .foregroundStyle(theme.colors.textSecondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Button(retryTitle, action: onRetry)
                    .buttonStyle(
                        .zincPrimary(
                            fullWidth: false,
                            verticalPadding: 10,
                            horizontalPadding: 16
                        )
                    )
            }
        }
    }
}
