import Foundation

public struct FavoriteGithubUser: Identifiable, Sendable, Equatable, Hashable {
    public let id: Int
    public let login: String
    public let avatarUrl: String
    public let htmlUrl: String
    public let createdAt: Date

    public init(
        id: Int,
        login: String,
        avatarUrl: String,
        htmlUrl: String,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.login = login
        self.avatarUrl = avatarUrl
        self.htmlUrl = htmlUrl
        self.createdAt = createdAt
    }
}
