public struct ObserveFavoriteUsersUseCase: Sendable {
    private let repository: any GithubRepository

    public init(repository: any GithubRepository) {
        self.repository = repository
    }

    public func callAsFunction() -> AsyncStream<[FavoriteGithubUser]> {
        repository.observeFavorites()
    }
}
