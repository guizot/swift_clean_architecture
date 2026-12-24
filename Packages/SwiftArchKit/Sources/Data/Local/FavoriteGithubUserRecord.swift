import Domain
import Foundation
import SwiftData

@Model
public final class FavoriteGithubUserRecord {
    @Attribute(.unique) public var id: Int
    public var login: String
    public var loginLowercased: String
    public var avatarUrl: String
    public var htmlUrl: String
    public var createdAt: Date

    public init(
        id: Int,
        login: String,
        avatarUrl: String,
        htmlUrl: String,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.login = login
        self.loginLowercased = login.lowercased()
        self.avatarUrl = avatarUrl
        self.htmlUrl = htmlUrl
        self.createdAt = createdAt
    }

    public convenience init(user: FavoriteGithubUser) {
        self.init(
            id: user.id,
            login: user.login,
            avatarUrl: user.avatarUrl,
            htmlUrl: user.htmlUrl,
            createdAt: user.createdAt
        )
    }

    public func update(from user: FavoriteGithubUser) {
        login = user.login
        loginLowercased = user.login.lowercased()
        avatarUrl = user.avatarUrl
        htmlUrl = user.htmlUrl
        createdAt = user.createdAt
    }

    public func toDomain() -> FavoriteGithubUser {
        FavoriteGithubUser(
            id: id,
            login: login,
            avatarUrl: avatarUrl,
            htmlUrl: htmlUrl,
            createdAt: createdAt
        )
    }
}
