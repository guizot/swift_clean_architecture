import Domain

public struct PresentationDependencies: Sendable {
    public let searchUsers: SearchGithubUsersUseCase
    public let getUserDetail: GetGithubUserDetailUseCase
    public let observeFavorites: ObserveFavoriteUsersUseCase
    public let getFavorites: GetFavoriteUsersUseCase
    public let observeIsFavorite: ObserveIsFavoriteUserUseCase
    public let toggleFavorite: ToggleFavoriteUserUseCase
    public let deleteFavorite: DeleteFavoriteUserUseCase
    public let restoreFavorite: RestoreFavoriteUserUseCase
    public let settings: SettingsUseCases

    public init(
        searchUsers: SearchGithubUsersUseCase,
        getUserDetail: GetGithubUserDetailUseCase,
        observeFavorites: ObserveFavoriteUsersUseCase,
        getFavorites: GetFavoriteUsersUseCase,
        observeIsFavorite: ObserveIsFavoriteUserUseCase,
        toggleFavorite: ToggleFavoriteUserUseCase,
        deleteFavorite: DeleteFavoriteUserUseCase,
        restoreFavorite: RestoreFavoriteUserUseCase,
        settings: SettingsUseCases
    ) {
        self.searchUsers = searchUsers
        self.getUserDetail = getUserDetail
        self.observeFavorites = observeFavorites
        self.getFavorites = getFavorites
        self.observeIsFavorite = observeIsFavorite
        self.toggleFavorite = toggleFavorite
        self.deleteFavorite = deleteFavorite
        self.restoreFavorite = restoreFavorite
        self.settings = settings
    }

    public init(
        githubRepository: any GithubRepository,
        settingsRepository: any SettingsRepository
    ) {
        self.init(
            searchUsers: SearchGithubUsersUseCase(repository: githubRepository),
            getUserDetail: GetGithubUserDetailUseCase(repository: githubRepository),
            observeFavorites: ObserveFavoriteUsersUseCase(repository: githubRepository),
            getFavorites: GetFavoriteUsersUseCase(repository: githubRepository),
            observeIsFavorite: ObserveIsFavoriteUserUseCase(repository: githubRepository),
            toggleFavorite: ToggleFavoriteUserUseCase(repository: githubRepository),
            deleteFavorite: DeleteFavoriteUserUseCase(repository: githubRepository),
            restoreFavorite: RestoreFavoriteUserUseCase(repository: githubRepository),
            settings: SettingsUseCases(repository: settingsRepository)
        )
    }
}
