public protocol GithubRepository: Sendable {
    func searchUsers(query: String, page: Int, pageSize: Int) async throws(GithubError) -> GithubSearchPage
    func getUserDetail(username: String) async throws(GithubError) -> GithubUserDetail
    func observeFavorites() -> AsyncStream<[FavoriteGithubUser]>
    func getFavorites() async throws(GithubError) -> [FavoriteGithubUser]
    func observeIsFavorite(login: String) -> AsyncStream<Bool>
    func saveFavorite(_ user: FavoriteGithubUser) async throws(GithubError)
    func deleteFavorite(id: Int) async throws(GithubError)
}
