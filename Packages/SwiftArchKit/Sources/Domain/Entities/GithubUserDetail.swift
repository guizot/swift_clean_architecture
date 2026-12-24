import Foundation

public struct GithubUserDetail: Identifiable, Sendable, Equatable, Hashable {
    public let id: Int
    public let login: String
    public let name: String?
    public let avatarUrl: String
    public let htmlUrl: String
    public let bio: String?
    public let company: String?
    public let location: String?
    public let blog: String?
    public let email: String?
    public let twitterUsername: String?
    public let type: String
    public let publicRepos: Int
    public let publicGists: Int
    public let followers: Int
    public let following: Int
    public let createdAt: String?

    public init(
        id: Int,
        login: String,
        name: String? = nil,
        avatarUrl: String,
        htmlUrl: String,
        bio: String? = nil,
        company: String? = nil,
        location: String? = nil,
        blog: String? = nil,
        email: String? = nil,
        twitterUsername: String? = nil,
        type: String = "User",
        publicRepos: Int = 0,
        publicGists: Int = 0,
        followers: Int = 0,
        following: Int = 0,
        createdAt: String? = nil
    ) {
        self.id = id
        self.login = login
        self.name = name
        self.avatarUrl = avatarUrl
        self.htmlUrl = htmlUrl
        self.bio = bio
        self.company = company
        self.location = location
        self.blog = blog
        self.email = email
        self.twitterUsername = twitterUsername
        self.type = type
        self.publicRepos = publicRepos
        self.publicGists = publicGists
        self.followers = followers
        self.following = following
        self.createdAt = createdAt
    }

    public var displayName: String {
        name ?? login
    }

    public func toFavorite(createdAt: Date = Date()) -> FavoriteGithubUser {
        FavoriteGithubUser(
            id: id,
            login: login,
            avatarUrl: avatarUrl,
            htmlUrl: htmlUrl,
            createdAt: createdAt
        )
    }
}
