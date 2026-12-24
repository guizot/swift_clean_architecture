public enum AppRoute: Hashable, Sendable {
    case githubList
    case githubDetail(username: String)
    case githubFavorites
    case settings
}
