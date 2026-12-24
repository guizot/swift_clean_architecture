import Domain

public struct GithubRepositoryImpl: GithubRepository, Sendable {
    private let remoteDataSource: any GithubRemoteDataSource
    private let localDataSource: any GithubLocalDataSource

    public init(
        remoteDataSource: any GithubRemoteDataSource,
        localDataSource: any GithubLocalDataSource
    ) {
        self.remoteDataSource = remoteDataSource
        self.localDataSource = localDataSource
    }

    public func searchUsers(
        query: String,
        page: Int,
        pageSize: Int
    ) async throws(GithubError) -> GithubSearchPage {
        let normalizedQuery = GithubSearchPolicy.normalizeQuery(query)
        let safePage = max(page, 1)
        let safePageSize = max(pageSize, 1)

        let response = try await remoteDataSource.searchUsers(
            query: normalizedQuery,
            page: safePage,
            pageSize: safePageSize
        )

        let rawItems = response.items ?? []
        var seenIDs = Set<Int>()
        var deduplicated: [GithubUser] = []
        deduplicated.reserveCapacity(rawItems.count)

        for dto in rawItems where seenIDs.insert(dto.id).inserted {
            deduplicated.append(GithubDTOMapper.mapUser(dto))
        }

        let totalCount = max(response.totalCount ?? deduplicated.count, 0)
        let loadedCount = ((safePage - 1) * safePageSize) + rawItems.count
        let hasMore =
            GithubSearchPolicy.nextPage(
                currentPage: safePage,
                lastPageCount: rawItems.count,
                loadedCount: loadedCount,
                totalCount: totalCount,
                pageSize: safePageSize
            ) != nil

        return GithubSearchPage(
            items: deduplicated,
            totalCount: totalCount,
            page: safePage,
            pageSize: safePageSize,
            hasMore: hasMore
        )
    }

    public func getUserDetail(username: String) async throws(GithubError) -> GithubUserDetail {
        let dto = try await remoteDataSource.getUserDetail(username: username)
        return GithubDTOMapper.mapUserDetail(dto)
    }

    public func observeFavorites() -> AsyncStream<[FavoriteGithubUser]> {
        localDataSource.observeFavorites()
    }

    public func getFavorites() async throws(GithubError) -> [FavoriteGithubUser] {
        try await localDataSource.getFavorites()
    }

    public func observeIsFavorite(login: String) -> AsyncStream<Bool> {
        localDataSource.observeIsFavorite(login: login)
    }

    public func saveFavorite(_ user: FavoriteGithubUser) async throws(GithubError) {
        try await localDataSource.saveFavorite(user)
    }

    public func deleteFavorite(id: Int) async throws(GithubError) {
        try await localDataSource.deleteFavorite(id: id)
    }
}
