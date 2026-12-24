import DesignSystem
import Domain
import SwiftUI

public struct GithubDetailView: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    @State private var viewModel: GithubDetailViewModel
    @State private var scrollOffset: CGFloat = 0

    public init(viewModel: GithubDetailViewModel) {
        self._viewModel = State(initialValue: viewModel)
    }

    public init(
        username: String,
        getUserDetail: GetGithubUserDetailUseCase,
        observeIsFavorite: ObserveIsFavoriteUserUseCase,
        toggleFavorite: ToggleFavoriteUserUseCase
    ) {
        self.init(
            viewModel: GithubDetailViewModel(
                username: username,
                getUserDetail: getUserDetail,
                observeIsFavorite: observeIsFavorite,
                toggleFavorite: toggleFavorite
            )
        )
    }

    public var body: some View {
        GeometryReader { proxy in
            let topInset = proxy.safeAreaInsets.top
            let bottomInset = proxy.safeAreaInsets.bottom
            let expandedHeight = theme.metrics.heroExpandedHeight
            let collapsedHeight = theme.metrics.heroCollapsedHeight

            ZStack(alignment: .top) {
                theme.colors.background
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        Color.clear
                            .frame(height: expandedHeight + topInset)

                        bodyContent(bottomInset: bottomInset)
                    }
                }
                .scrollIndicators(.hidden)
                .ignoresSafeArea(edges: .top)
                .onScrollGeometryChange(for: CGFloat.self) { geometry in
                    geometry.contentOffset.y + geometry.contentInsets.top
                } action: { _, newOffset in
                    scrollOffset = newOffset
                }

                collapsingHeroHeader(
                    width: proxy.size.width,
                    topInset: topInset,
                    expandedHeight: expandedHeight,
                    collapsedHeight: collapsedHeight
                )
            }
        }
        .modifier(HeroNavigationBarModifier())
        .toastOverlay(
            viewModel.toast,
            onDismiss: {
                viewModel.dismissToast()
            }
        )
        .task {
            viewModel.startObservingFavorite()
            await viewModel.load()
        }
        .onDisappear {
            viewModel.stopObservingFavorite()
        }
    }

    // MARK: - Collapsing Hero Header

    private func collapsingHeroHeader(
        width: CGFloat,
        topInset: CGFloat,
        expandedHeight: CGFloat,
        collapsedHeight: CGFloat
    ) -> some View {
        let collapseRange = max(expandedHeight - collapsedHeight, 1)
        let clampedScroll = max(0, scrollOffset)
        let overscroll = max(0, -scrollOffset)
        let progress = min(clampedScroll / collapseRange, 1)
        let currentHeight = max(collapsedHeight, expandedHeight - clampedScroll) + topInset + overscroll
        let imageOpacity = max(0, 1 - progress * 1.15)
        let stretchScale = 1 + (overscroll / expandedHeight) * 0.35

        let titleFontSize = 26 - (6 * progress)
        let titleLeading = 20 + (52 * progress)
        let titleTrailing = 20 + (84 * progress)

        return ZStack(alignment: .bottomLeading) {
            ZincPalette.zinc900.color

            heroAvatarView(width: width, height: currentHeight)
                .scaleEffect(stretchScale)
                .offset(y: -clampedScroll * 0.25)
                .opacity(imageOpacity)

            LinearGradient(
                stops: [
                    .init(color: ZincPalette.heroScrimTop.color, location: 0.0),
                    .init(color: ZincPalette.heroScrimMiddle.color, location: 0.45),
                    .init(color: ZincPalette.heroScrimBottom.color, location: 1.0),
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Text(viewModel.displayTitle)
                .font(theme.font(size: titleFontSize, weight: .semibold))
                .foregroundStyle(ZincPalette.zinc50.color)
                .lineLimit(1)
                .truncationMode(.tail)
                .padding(.leading, titleLeading)
                .padding(.trailing, titleTrailing)
                .padding(.bottom, 16)
        }
        .frame(width: width, height: currentHeight)
        .clipped()
        .overlay(alignment: .top) {
            pinnedToolbar(topInset: topInset, toolbarHeight: collapsedHeight)
        }
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(theme.colors.border)
                .frame(height: theme.metrics.borderWidth)
        }
        .ignoresSafeArea(edges: .top)
    }

    @ViewBuilder
    private func heroAvatarView(width: CGFloat, height: CGFloat) -> some View {
        let trimmed = viewModel.detail?.avatarUrl.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if let url = URL(string: trimmed), !trimmed.isEmpty {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(width: width, height: height)
                case .empty, .failure:
                    heroAvatarFallback
                        .frame(width: width, height: height)
                @unknown default:
                    heroAvatarFallback
                        .frame(width: width, height: height)
                }
            }
        } else {
            heroAvatarFallback
                .frame(width: width, height: height)
        }
    }

    private var heroAvatarFallback: some View {
        ZStack {
            ZincPalette.zinc900.color
            Image(systemName: "person.fill")
                .font(.system(size: 72, weight: .regular))
                .foregroundStyle(ZincPalette.zinc400.color)
        }
    }

    private func pinnedToolbar(topInset: CGFloat, toolbarHeight: CGFloat) -> some View {
        HStack(spacing: 8) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(ZincPalette.zinc50.color)
                    .frame(width: 40, height: 40)
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back")

            Spacer()

            if let shareText = viewModel.shareText {
                ShareLink(item: shareText) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(ZincPalette.zinc50.color)
                        .frame(width: 40, height: 40)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Share profile")

                Button {
                    Task {
                        await viewModel.toggleFavorite()
                    }
                } label: {
                    Image(systemName: viewModel.isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 19, weight: .medium))
                        .foregroundStyle(
                            viewModel.isFavorite
                                ? theme.colors.favoriteActive
                                : ZincPalette.zinc50.color
                        )
                        .frame(width: 40, height: 40)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    viewModel.isFavorite ? "Remove from favorites" : "Add to favorites"
                )
            }
        }
        .padding(.horizontal, 12)
        .frame(height: toolbarHeight)
        .padding(.top, topInset)
    }

    // MARK: - Body Content

    @ViewBuilder
    private func bodyContent(bottomInset: CGFloat) -> some View {
        if viewModel.isLoading && viewModel.detail == nil {
            VStack(spacing: 12) {
                ProgressView()
                    .tint(theme.colors.primary)
                Text("Loading...")
                    .font(theme.subtitleFont)
                    .foregroundStyle(theme.colors.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 80)
            .padding(.bottom, 40 + bottomInset)
        } else if let errorMessage = viewModel.errorMessage, viewModel.detail == nil {
            ErrorStateView(message: errorMessage) {
                Task {
                    await viewModel.load()
                }
            }
            .padding(.top, 24)
            .padding(.bottom, 24 + bottomInset)
        } else if let detail = viewModel.detail {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(detail.displayName)
                        .font(theme.detailNameFont)
                        .foregroundStyle(theme.colors.textPrimary)

                    Text("@\(detail.login)")
                        .font(theme.subtitleFont)
                        .foregroundStyle(theme.colors.textSecondary)

                    if let bio = detail.bio?.trimmingCharacters(in: .whitespacesAndNewlines), !bio.isEmpty {
                        Text(bio)
                            .font(theme.bodyFont)
                            .foregroundStyle(theme.colors.textPrimary)
                            .padding(.top, 4)
                    }
                }

                statsCard(detail: detail)

                if let browserURL = viewModel.browserURL {
                    Button {
                        openURL(browserURL)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "arrow.up.right.square")
                                .font(.system(size: 16, weight: .semibold))
                            Text("Open in Browser")
                        }
                    }
                    .buttonStyle(.zincPrimary(fullWidth: true))
                }

                if !viewModel.profileInfoRows.isEmpty {
                    profileInfoCard(rows: viewModel.profileInfoRows)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 20 + bottomInset)
        }
    }

    private func statsCard(detail: GithubUserDetail) -> some View {
        ZincCard(padding: 16) {
            HStack(spacing: 0) {
                statColumn(label: "Followers", value: detail.followers)
                statColumn(label: "Following", value: detail.following)
                statColumn(label: "Repos", value: detail.publicRepos)
                statColumn(label: "Gists", value: detail.publicGists)
            }
        }
    }

    private func statColumn(label: String, value: Int) -> some View {
        VStack(spacing: 4) {
            Text(value.formatted())
                .font(theme.font(size: 18, weight: .bold))
                .foregroundStyle(theme.colors.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Text(label)
                .font(theme.labelFont)
                .foregroundStyle(theme.colors.textSecondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
    }

    private func profileInfoCard(rows: [ProfileInfoRow]) -> some View {
        ZincCard(padding: 0) {
            VStack(spacing: 0) {
                ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                    profileInfoRowView(row)

                    if index < rows.count - 1 {
                        Rectangle()
                            .fill(theme.colors.border)
                            .frame(height: theme.metrics.borderWidth)
                    }
                }
            }
        }
    }

    private func profileInfoRowView(_ row: ProfileInfoRow) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(row.label)
                .font(theme.labelFont)
                .foregroundStyle(theme.colors.textSecondary)

            if let url = row.url {
                Button {
                    openURL(url)
                } label: {
                    HStack(spacing: 6) {
                        Text(row.value)
                            .font(theme.subtitleFont)
                            .foregroundStyle(theme.colors.primary)
                            .underline()
                            .multilineTextAlignment(.leading)

                        Spacer(minLength: 4)

                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(theme.colors.primary)
                    }
                }
                .buttonStyle(.plain)
            } else {
                Text(row.value)
                    .font(theme.subtitleFont)
                    .foregroundStyle(theme.colors.textPrimary)
                    .textSelection(.enabled)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

private struct HeroNavigationBarModifier: ViewModifier {
    func body(content: Content) -> some View {
        #if os(iOS)
            content
                .toolbar(.hidden, for: .navigationBar)
                .toolbarColorScheme(.dark, for: .navigationBar)
        #else
            content
                .navigationTitle("")
        #endif
    }
}
