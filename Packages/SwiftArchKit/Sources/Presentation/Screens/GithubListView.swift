import DesignSystem
import Domain
import SwiftUI

public struct GithubListView: View {
    @Environment(\.appTheme) private var theme
    @State private var viewModel: GithubListViewModel
    @FocusState private var isSearchFocused: Bool
    @State private var sharePayload: SharePayload?

    private let onSelectUser: (GithubUser) -> Void
    private let onOpenFavorites: () -> Void

    public init(
        viewModel: GithubListViewModel,
        onSelectUser: @escaping (GithubUser) -> Void,
        onOpenFavorites: @escaping () -> Void
    ) {
        self._viewModel = State(initialValue: viewModel)
        self.onSelectUser = onSelectUser
        self.onOpenFavorites = onOpenFavorites
    }

    public init(
        searchUsers: SearchGithubUsersUseCase,
        onSelectUser: @escaping (GithubUser) -> Void,
        onOpenFavorites: @escaping () -> Void
    ) {
        self.init(
            viewModel: GithubListViewModel(searchUsers: searchUsers),
            onSelectUser: onSelectUser,
            onOpenFavorites: onOpenFavorites
        )
    }

    public var body: some View {
        ZStack {
            theme.colors.background
                .ignoresSafeArea()

            contentView
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            VStack(spacing: 0) {
                if viewModel.isSearchOpen {
                    searchBarContainer
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
                Rectangle()
                    .fill(theme.colors.border)
                    .frame(height: theme.metrics.borderWidth)
            }
            .animation(.easeOut(duration: 0.2), value: viewModel.isSearchOpen)
        }
        .zincNavigationBar(title: "GitHub List", showsBottomHairline: false)
        .toolbar {
            ToolbarItemGroup(placement: .swiftArchTrailing) {
                if !viewModel.isSearchOpen {
                    Button(action: onOpenFavorites) {
                        Image(systemName: "heart")
                            .font(.system(size: 17, weight: .medium))
                            .foregroundStyle(theme.colors.textPrimary)
                    }
                    .accessibilityLabel("GitHub Favorites")
                }

                Button {
                    if viewModel.isSearchOpen {
                        isSearchFocused = false
                        viewModel.closeSearch()
                    } else {
                        viewModel.openSearch()
                        isSearchFocused = true
                    }
                } label: {
                    Image(systemName: viewModel.isSearchOpen ? "xmark" : "magnifyingglass")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(theme.colors.textPrimary)
                }
                .accessibilityLabel(viewModel.isSearchOpen ? "Close search" : "Search users")
            }
        }
        .task {
            await viewModel.loadInitialIfNeeded()
        }
        .onDisappear {
            viewModel.cancelPendingTasks()
        }
        .modifier(ShareSheetPresenter(payload: $sharePayload))
    }

    private var searchBarContainer: some View {
        let searchBinding = Binding(
            get: { viewModel.searchText },
            set: { viewModel.updateSearchText($0) }
        )

        return HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(theme.colors.textSecondary)
                .accessibilityHidden(true)

            TextField(
                "",
                text: searchBinding,
                prompt: Text("Search GitHub users...")
                    .foregroundStyle(theme.colors.textSecondary)
            )
            .font(theme.font(size: 15, weight: .regular))
            .foregroundStyle(theme.colors.textPrimary)
            .focused($isSearchFocused)
            .autocorrectionDisabled()
            .submitLabel(.search)
            .modifier(DisableAutoCapitalizationModifier())

            if !viewModel.searchText.isEmpty {
                Button {
                    viewModel.clearSearchText()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(theme.colors.textSecondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .adaptiveGlassPill(cornerRadius: theme.searchPillRadius)
        .padding(.horizontal, theme.listHorizontalPadding)
        .padding(.vertical, 10)
        .background(theme.colors.surface)
    }

    @ViewBuilder
    private var contentView: some View {
        if viewModel.isInitialLoading && viewModel.items.isEmpty {
            ScrollView {
                ListSkeletonView(count: 8)
                    .padding(.vertical, 12)
            }
            .adaptiveScrollEdgeEffect()
        } else if let initialError = viewModel.initialError, viewModel.items.isEmpty {
            ErrorStateView(message: initialError) {
                Task {
                    await viewModel.retryInitial()
                }
            }
        } else if viewModel.items.isEmpty {
            ScrollView {
                EmptyStateView(
                    systemImage: "magnifyingglass",
                    title: "No users found",
                    subtitle: "Try another username or pull down to refresh."
                )
                .containerRelativeFrame(.vertical)
            }
            .refreshable {
                await viewModel.refresh()
            }
            .adaptiveScrollEdgeEffect()
        } else {
            List {
                ForEach(viewModel.items) { user in
                    CommonItemCard(
                        title: user.login,
                        subtitle: user.htmlUrl,
                        avatarUrl: user.avatarUrl
                    ) {
                        onSelectUser(user)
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
                        shareSwipeAction(for: user)
                    }
                    .onAppear {
                        Task {
                            await viewModel.loadNextPageIfNeeded(currentItem: user)
                        }
                    }
                }

                if viewModel.isAppending {
                    HStack {
                        Spacer()
                        ProgressView()
                            .tint(theme.colors.primary)
                            .padding(.vertical, 16)
                        Spacer()
                    }
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                } else if let appendError = viewModel.appendError {
                    ErrorStateView(
                        message: appendError,
                        isCompact: true
                    ) {
                        Task {
                            await viewModel.retryAppend()
                        }
                    }
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .listRowInsets(
                        EdgeInsets(
                            top: 6,
                            leading: theme.listHorizontalPadding,
                            bottom: 12,
                            trailing: theme.listHorizontalPadding
                        )
                    )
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
    private func shareSwipeAction(for user: GithubUser) -> some View {
        let text = viewModel.shareText(for: user)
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

private struct DisableAutoCapitalizationModifier: ViewModifier {
    func body(content: Content) -> some View {
        #if os(iOS)
            content.textInputAutocapitalization(.never)
        #else
            content
        #endif
    }
}

private struct ShareSheetPresenter: ViewModifier {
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
