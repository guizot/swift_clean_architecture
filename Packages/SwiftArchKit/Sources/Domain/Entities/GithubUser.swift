public struct GithubUser: Identifiable, Sendable, Equatable, Hashable {
    public let id: Int
    public let login: String
    public let avatarUrl: String
    public let htmlUrl: String
    public let type: String

    public init(
        id: Int,
        login: String,
        avatarUrl: String,
        htmlUrl: String,
        type: String = "User"
    ) {
        self.id = id
        self.login = login
        self.avatarUrl = avatarUrl
        self.htmlUrl = htmlUrl
        self.type = type
    }
}
