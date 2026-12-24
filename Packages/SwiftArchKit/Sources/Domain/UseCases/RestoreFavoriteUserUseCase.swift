public struct RestoreFavoriteUserUseCase: Sendable {
    private let repository: any GithubRepository

    public init(repository: any GithubRepository) {
        self.repository = repository
    }

    public func callAsFunction(_ user: FavoriteGithubUser) async throws(GithubError) {
        try await repository.saveFavorite(user)
    }
}
