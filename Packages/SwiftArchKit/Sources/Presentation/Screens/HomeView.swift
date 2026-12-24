import DesignSystem
import SwiftUI

public struct HomeView: View {
    @Environment(\.appTheme) private var theme

    private let onNavigate: (AppRoute) -> Void

    public init(onNavigate: @escaping (AppRoute) -> Void) {
        self.onNavigate = onNavigate
    }

    public var body: some View {
        ZStack {
            theme.colors.background
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: theme.listItemSpacing) {
                    CommonItemCard(
                        title: "GitHub List",
                        subtitle: "REST API, async pagination, SwiftData favorites",
                        showsAvatar: false
                    ) {
                        onNavigate(.githubList)
                    }
                }
                .padding(.horizontal, theme.listHorizontalPadding)
                .padding(.vertical, 12)
            }
            .adaptiveScrollEdgeEffect()
        }
        .zincNavigationBar(title: "Swift Arch")
        .toolbar {
            ToolbarItem(placement: .swiftArchTrailing) {
                Button {
                    onNavigate(.settings)
                } label: {
                    Image(systemName: "gearshape")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(theme.colors.textPrimary)
                }
                .accessibilityLabel("Settings")
            }
        }
    }
}
