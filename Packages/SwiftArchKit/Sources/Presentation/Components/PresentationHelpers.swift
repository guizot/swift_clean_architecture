import DesignSystem
import SwiftUI

#if os(iOS)
    import UIKit
#endif

struct SharePayload: Identifiable, Sendable {
    let id = UUID()
    let text: String
}

#if os(iOS)
    struct ShareSheetView: UIViewControllerRepresentable {
        let text: String

        func makeUIViewController(context: Context) -> UIActivityViewController {
            UIActivityViewController(activityItems: [text], applicationActivities: nil)
        }

        func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
    }
#endif

extension ToolbarItemPlacement {
    static var swiftArchTrailing: ToolbarItemPlacement {
        #if os(iOS)
            return .topBarTrailing
        #else
            return .primaryAction
        #endif
    }
}

private struct ZincNavigationBarModifier: ViewModifier {
    @Environment(\.appTheme) private var theme
    let title: String
    let showsBottomHairline: Bool

    func body(content: Content) -> some View {
        let base =
            content
            .navigationTitle(title)
            .safeAreaInset(edge: .top, spacing: 0) {
                if showsBottomHairline {
                    Rectangle()
                        .fill(theme.colors.border)
                        .frame(height: theme.metrics.borderWidth)
                }
            }

        #if os(iOS)
            base
                .navigationBarTitleDisplayMode(.inline)
                .toolbarBackground(theme.colors.surface, for: .navigationBar)
                .toolbarBackgroundVisibility(.visible, for: .navigationBar)
        #else
            base
        #endif
    }
}

extension View {
    func zincNavigationBar(
        title: String,
        showsBottomHairline: Bool = true
    ) -> some View {
        modifier(
            ZincNavigationBarModifier(
                title: title,
                showsBottomHairline: showsBottomHairline
            )
        )
    }
}

/// Wrapping horizontal layout for capsule filter chips.
struct ChipFlowLayout: Layout {
    var horizontalSpacing: CGFloat = 10
    var verticalSpacing: CGFloat = 10

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var rowHeight: CGFloat = 0
        var totalWidth: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX > 0, currentX + size.width > maxWidth {
                currentX = 0
                currentY += rowHeight + verticalSpacing
                rowHeight = 0
            }
            currentX += size.width + horizontalSpacing
            rowHeight = max(rowHeight, size.height)
            totalWidth = max(totalWidth, currentX - horizontalSpacing)
        }

        let resolvedWidth = proposal.width ?? totalWidth
        return CGSize(width: resolvedWidth, height: currentY + rowHeight)
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) {
        var currentX = bounds.minX
        var currentY = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX > bounds.minX, currentX + size.width > bounds.maxX {
                currentX = bounds.minX
                currentY += rowHeight + verticalSpacing
                rowHeight = 0
            }

            subview.place(
                at: CGPoint(x: currentX, y: currentY),
                anchor: .topLeading,
                proposal: ProposedViewSize(size)
            )
            currentX += size.width + horizontalSpacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
