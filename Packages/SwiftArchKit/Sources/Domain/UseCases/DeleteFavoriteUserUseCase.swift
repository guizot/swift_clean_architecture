public struct DeleteFavoriteUserUseCase: Sendable {
    private let repository: any GithubRepository

    public init(repository: any GithubRepository) {
        self.repository = repository
    }

    public func callAsFunction(id: Int) async throws(GithubError) {
        try await repository.deleteFavorite(id: id)
    }
}
