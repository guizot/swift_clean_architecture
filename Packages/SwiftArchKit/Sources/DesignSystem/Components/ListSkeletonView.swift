import SwiftUI

/// Pulsing placeholder list matching `CommonItemCard` geometry (`56pt` circle + two rounded bars).
public struct ListSkeletonView: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isPulsing = false

    private let count: Int
    private let horizontalPadding: CGFloat?

    public init(count: Int = 8, horizontalPadding: CGFloat? = nil) {
        self.count = max(0, count)
        self.horizontalPadding = horizontalPadding
    }

    public var body: some View {
        VStack(spacing: theme.listItemSpacing) {
            ForEach(0..<count, id: \.self) { index in
                skeletonCard(index: index)
            }
        }
        .padding(.horizontal, horizontalPadding ?? theme.listHorizontalPadding)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Loading items")
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 0.95).repeatForever(autoreverses: true)) {
                isPulsing = true
            }
        }
    }

    private func skeletonCard(index: Int) -> some View {
        let shape = RoundedRectangle(cornerRadius: theme.cardRadius, style: .continuous)
        let pulseOpacity: Double = reduceMotion ? 0.8 : (isPulsing ? 0.45 : 0.95)
        let titleWidth: CGFloat = index.isMultiple(of: 2) ? 140 : 172

        return HStack(spacing: 14) {
            Circle()
                .fill(theme.colors.surfaceSubtle)
                .frame(width: theme.metrics.avatarSize, height: theme.metrics.avatarSize)

            VStack(alignment: .leading, spacing: 8) {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(theme.colors.surfaceElevated)
                    .frame(width: titleWidth, height: 15)

                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(theme.colors.surfaceSubtle)
                    .frame(maxWidth: 220, maxHeight: 12)
                    .frame(height: 12)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(theme.colors.surfaceSubtle)
                .frame(width: 8, height: 14)
        }
        .opacity(pulseOpacity)
        .padding(theme.cardPadding)
        .background(theme.colors.surface, in: shape)
        .overlay {
            shape.strokeBorder(theme.colors.border, lineWidth: theme.metrics.borderWidth)
        }
    }
}
