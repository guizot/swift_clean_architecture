public struct SearchGithubUsersUseCase: Sendable {
    private let repository: any GithubRepository

    public init(repository: any GithubRepository) {
        self.repository = repository
    }

    public func callAsFunction(
        query: String,
        page: Int = 1,
        pageSize: Int = GithubSearchPolicy.defaultPageSize
    ) async throws(GithubError) -> GithubSearchPage {
        let normalizedQuery = GithubSearchPolicy.normalizeQuery(query)
        let safePage = max(page, 1)
        let safePageSize = max(pageSize, 1)
        return try await repository.searchUsers(
            query: normalizedQuery,
            page: safePage,
            pageSize: safePageSize
        )
    }
}
