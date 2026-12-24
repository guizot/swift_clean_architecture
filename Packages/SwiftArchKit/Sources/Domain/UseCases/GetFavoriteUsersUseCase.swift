public struct GetFavoriteUsersUseCase: Sendable {
    private let repository: any GithubRepository

    public init(repository: any GithubRepository) {
        self.repository = repository
    }

    public func callAsFunction() async throws(GithubError) -> [FavoriteGithubUser] {
        try await repository.getFavorites()
    }
}
