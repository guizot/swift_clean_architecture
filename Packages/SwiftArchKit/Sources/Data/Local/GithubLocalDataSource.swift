import Domain

public protocol GithubLocalDataSource: Sendable {
    func observeFavorites() -> AsyncStream<[FavoriteGithubUser]>
    func getFavorites() async throws(GithubError) -> [FavoriteGithubUser]
    func observeIsFavorite(login: String) -> AsyncStream<Bool>
    func saveFavorite(_ user: FavoriteGithubUser) async throws(GithubError)
    func deleteFavorite(id: Int) async throws(GithubError)
}
