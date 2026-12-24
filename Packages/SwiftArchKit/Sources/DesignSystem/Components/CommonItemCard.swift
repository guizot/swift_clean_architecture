import SwiftUI

/// Reusable list row card with `56pt` circular avatar, bold `16pt` title,
/// secondary `13pt` subtitle, and trailing chevron.
public struct CommonItemCard: View {
    @Environment(\.appTheme) private var theme

    private let title: String
    private let subtitle: String
    private let avatarUrl: String?
    private let showsAvatar: Bool
    private let placeholderSystemImage: String
    private let onTap: (() -> Void)?

    public init(
        title: String,
        subtitle: String,
        avatarUrl: String? = nil,
        showsAvatar: Bool = true,
        placeholderSystemImage: String = "person.fill",
        onTap: (() -> Void)? = nil
    ) {
        self.title = title
        self.subtitle = subtitle
        self.avatarUrl = avatarUrl
        self.showsAvatar = showsAvatar
        self.placeholderSystemImage = placeholderSystemImage
        self.onTap = onTap
    }

    public var body: some View {
        if let onTap {
            Button(action: onTap) {
                cardContent
            }
            .buttonStyle(.plain)
        } else {
            cardContent
        }
    }

    private var cardContent: some View {
        let shape = RoundedRectangle(cornerRadius: theme.cardRadius, style: .continuous)

        return HStack(spacing: 14) {
            if showsAvatar {
                avatarView
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(theme.cardTitleFont)
                    .foregroundStyle(theme.colors.textPrimary)
                    .lineLimit(1)

                Text(subtitle)
                    .font(theme.cardSubtitleFont)
                    .foregroundStyle(theme.colors.textSecondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(theme.colors.textSecondary)
                .accessibilityHidden(true)
        }
        .padding(theme.cardPadding)
        .background(theme.colors.surface, in: shape)
        .overlay {
            shape.strokeBorder(theme.colors.border, lineWidth: theme.metrics.borderWidth)
        }
        .contentShape(shape)
    }

    @ViewBuilder
    private var avatarView: some View {
        let size = theme.metrics.avatarSize
        let trimmed = avatarUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        if let url = URL(string: trimmed), !trimmed.isEmpty {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure, .empty:
                    avatarPlaceholder
                @unknown default:
                    avatarPlaceholder
                }
            }
            .frame(width: size, height: size)
            .clipShape(Circle())
            .overlay {
                Circle().strokeBorder(theme.colors.border, lineWidth: 0.5)
            }
        } else {
            avatarPlaceholder
                .frame(width: size, height: size)
                .clipShape(Circle())
                .overlay {
                    Circle().strokeBorder(theme.colors.border, lineWidth: 0.5)
                }
        }
    }

    private var avatarPlaceholder: some View {
        ZStack {
            Circle()
                .fill(theme.colors.surfaceSubtle)

            Image(systemName: placeholderSystemImage)
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(theme.colors.textSecondary)
        }
    }
}
