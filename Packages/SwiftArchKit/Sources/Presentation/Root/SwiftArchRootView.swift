import DesignSystem
import Domain
import SwiftUI

public struct SwiftArchRootView: View {
    private let dependencies: PresentationDependencies
    @State private var settingsViewModel: SettingsViewModel
    @State private var path: [AppRoute] = []
    @Environment(\.colorScheme) private var systemColorScheme

    public init(
        dependencies: PresentationDependencies,
        settingsViewModel: SettingsViewModel? = nil
    ) {
        self.dependencies = dependencies
        self._settingsViewModel = State(
            initialValue: settingsViewModel ?? SettingsViewModel(useCases: dependencies.settings)
        )
    }

    public var body: some View {
        let resolvedTheme = AppTheme.resolved(
            settings: settingsViewModel.settings,
            systemColorScheme: systemColorScheme
        )

        NavigationStack(path: $path) {
            HomeView { route in
                path.append(route)
            }
            .navigationDestination(for: AppRoute.self) { route in
                destinationView(for: route)
            }
        }
        .appTheme(resolvedTheme)
        .tint(resolvedTheme.colors.primary)
        .preferredColorScheme(settingsViewModel.settings.themeMode.preferredColorScheme)
        .onOpenURL { url in
            handleDeepLink(url)
        }
    }

    @ViewBuilder
    private func destinationView(for route: AppRoute) -> some View {
        switch route {
        case .githubList:
            GithubListView(
                searchUsers: dependencies.searchUsers,
                onSelectUser: { user in
                    path.append(.githubDetail(username: user.login))
                },
                onOpenFavorites: {
                    path.append(.githubFavorites)
                }
            )

        case .githubDetail(let username):
            GithubDetailView(
                username: username,
                getUserDetail: dependencies.getUserDetail,
                observeIsFavorite: dependencies.observeIsFavorite,
                toggleFavorite: dependencies.toggleFavorite
            )

        case .githubFavorites:
            GithubFavoriteView(
                observeFavorites: dependencies.observeFavorites,
                getFavorites: dependencies.getFavorites,
                deleteFavorite: dependencies.deleteFavorite,
                restoreFavorite: dependencies.restoreFavorite,
                onSelectFavorite: { favorite in
                    path.append(.githubDetail(username: favorite.login))
                }
            )

        case .settings:
            SettingsView(viewModel: settingsViewModel)
        }
    }

    private func handleDeepLink(_ url: URL) {
        guard let route = DeepLinkParser.parse(url) else { return }
        switch route {
        case .githubList:
            path = [.githubList]
        case .githubFavorites:
            path = [.githubList, .githubFavorites]
        case .githubDetail(let username):
            path = [.githubList, .githubDetail(username: username)]
        case .settings:
            path = [.settings]
        }
    }
}
