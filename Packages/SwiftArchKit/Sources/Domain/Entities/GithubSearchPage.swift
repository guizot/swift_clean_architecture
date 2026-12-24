public struct GithubSearchPage: Sendable, Equatable, Hashable {
    public let items: [GithubUser]
    public let totalCount: Int
    public let page: Int
    public let pageSize: Int
    public let hasMore: Bool

    public init(
        items: [GithubUser],
        totalCount: Int,
        page: Int,
        pageSize: Int,
        hasMore: Bool
    ) {
        self.items = items
        self.totalCount = totalCount
        self.page = page
        self.pageSize = pageSize
        self.hasMore = hasMore
    }
}
