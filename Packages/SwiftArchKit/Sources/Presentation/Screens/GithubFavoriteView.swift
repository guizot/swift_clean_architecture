import DesignSystem
import Domain
import SwiftUI

public struct GithubFavoriteView: View {
    @Environment(\.appTheme) private var theme
    @State private var viewModel: GithubFavoriteViewModel
    @State private var sharePayload: SharePayload?

    private let onSelectFavorite: (FavoriteGithubUser) -> Void

    public init(
        viewModel: GithubFavoriteViewModel,
        onSelectFavorite: @escaping (FavoriteGithubUser) -> Void
    ) {
        self._viewModel = State(initialValue: viewModel)
        self.onSelectFavorite = onSelectFavorite
    }

    public init(
        observeFavorites: ObserveFavoriteUsersUseCase,
        getFavorites: GetFavoriteUsersUseCase,
        deleteFavorite: DeleteFavoriteUserUseCase,
        restoreFavorite: RestoreFavoriteUserUseCase,
        onSelectFavorite: @escaping (FavoriteGithubUser) -> Void
    ) {
        self.init(
            viewModel: GithubFavoriteViewModel(
                observeFavorites: observeFavorites,
                getFavorites: getFavorites,
                deleteFavorite: deleteFavorite,
                restoreFavorite: restoreFavorite
            ),
            onSelectFavorite: onSelectFavorite
        )
    }

    public var body: some View {
        ZStack {
            theme.colors.background
                .ignoresSafeArea()

            contentView
        }
        .zincNavigationBar(title: "GitHub Favorites")
        .toastOverlay(
            viewModel.toast,
            onAction: {
                Task {
                    await viewModel.undoDelete()
                }
            },
            onDismiss: {
                viewModel.dismissToast()
            }
        )
        .onAppear {
            viewModel.startObserving()
        }
        .onDisappear {
            viewModel.stopObserving()
        }
        .modifier(FavoriteShareSheetPresenter(payload: $sharePayload))
    }

    @ViewBuilder
    private var contentView: some View {
        if viewModel.isLoading && viewModel.favorites.isEmpty {
            ScrollView {
                ListSkeletonView(count: 5)
                    .padding(.vertical, 12)
            }
            .adaptiveScrollEdgeEffect()
        } else if let errorMessage = viewModel.errorMessage, viewModel.favorites.isEmpty {
            ErrorStateView(message: errorMessage) {
                Task {
                    await viewModel.refresh()
                }
            }
        } else if viewModel.favorites.isEmpty {
            ScrollView {
                EmptyStateView(
                    systemImage: "heart",
                    title: "No favorite users yet",
                    subtitle: "Tap the heart icon on a user's profile to save them here."
                )
                .containerRelativeFrame(.vertical)
            }
            .refreshable {
                await viewModel.refresh()
            }
            .adaptiveScrollEdgeEffect()
        } else {
            List {
                ForEach(viewModel.favorites) { favorite in
                    CommonItemCard(
                        title: favorite.login,
                        subtitle: favorite.htmlUrl,
                        avatarUrl: favorite.avatarUrl
                    ) {
                        onSelectFavorite(favorite)
                    }
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .listRowInsets(
                        EdgeInsets(
                            top: theme.listItemSpacing / 2,
                            leading: theme.listHorizontalPadding,
                            bottom: theme.listItemSpacing / 2,
                            trailing: theme.listHorizontalPadding
                        )
                    )
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            Task {
                                await viewModel.delete(favorite)
                            }
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                        .tint(theme.colors.error)

                        shareSwipeAction(for: favorite)
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .contentMargins(.top, 6, for: .scrollContent)
            .contentMargins(.bottom, 12, for: .scrollContent)
            .refreshable {
                await viewModel.refresh()
            }
            .adaptiveScrollEdgeEffect()
        }
    }

    @ViewBuilder
    private func shareSwipeAction(for favorite: FavoriteGithubUser) -> some View {
        let text = viewModel.shareText(for: favorite)
        #if os(iOS)
            Button {
                sharePayload = SharePayload(text: text)
            } label: {
                Label("Share", systemImage: "square.and.arrow.up")
            }
            .tint(theme.colors.primary)
        #else
            ShareLink(item: text) {
                Label("Share", systemImage: "square.and.arrow.up")
            }
            .tint(theme.colors.primary)
        #endif
    }
}

private struct FavoriteShareSheetPresenter: ViewModifier {
    @Binding var payload: SharePayload?

    func body(content: Content) -> some View {
        #if os(iOS)
            content.sheet(item: $payload) { item in
                ShareSheetView(text: item.text)
                    .presentationDetents([.medium, .large])
            }
        #else
            content
        #endif
    }
}
