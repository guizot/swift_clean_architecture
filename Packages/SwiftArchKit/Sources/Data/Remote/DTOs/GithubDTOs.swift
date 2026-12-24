import Foundation

public struct GithubSearchResponseDTO: Decodable, Sendable, Equatable {
    public let totalCount: Int?
    public let incompleteResults: Bool?
    public let items: [GithubUserDTO]?

    public init(
        totalCount: Int? = nil,
        incompleteResults: Bool? = nil,
        items: [GithubUserDTO]? = nil
    ) {
        self.totalCount = totalCount
        self.incompleteResults = incompleteResults
        self.items = items
    }

    private enum CodingKeys: String, CodingKey {
        case totalCount = "total_count"
        case incompleteResults = "incomplete_results"
        case items
    }
}

public struct GithubUserDTO: Decodable, Sendable, Equatable {
    public let id: Int
    public let login: String
    public let avatarUrl: String?
    public let htmlUrl: String?
    public let url: String?
    public let type: String?
    public let siteAdmin: Bool?
    public let score: Double?

    public init(
        id: Int,
        login: String,
        avatarUrl: String? = nil,
        htmlUrl: String? = nil,
        url: String? = nil,
        type: String? = nil,
        siteAdmin: Bool? = nil,
        score: Double? = nil
    ) {
        self.id = id
        self.login = login
        self.avatarUrl = avatarUrl
        self.htmlUrl = htmlUrl
        self.url = url
        self.type = type
        self.siteAdmin = siteAdmin
        self.score = score
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case login
        case avatarUrl = "avatar_url"
        case htmlUrl = "html_url"
        case url
        case type
        case siteAdmin = "site_admin"
        case score
    }
}

public struct GithubUserDetailDTO: Decodable, Sendable, Equatable {
    public let id: Int
    public let login: String
    public let name: String?
    public let avatarUrl: String?
    public let htmlUrl: String?
    public let url: String?
    public let bio: String?
    public let company: String?
    public let location: String?
    public let blog: String?
    public let email: String?
    public let twitterUsername: String?
    public let type: String?
    public let hireable: Bool?
    public let publicRepos: Int?
    public let publicGists: Int?
    public let followers: Int?
    public let following: Int?
    public let createdAt: String?
    public let updatedAt: String?

    public init(
        id: Int,
        login: String,
        name: String? = nil,
        avatarUrl: String? = nil,
        htmlUrl: String? = nil,
        url: String? = nil,
        bio: String? = nil,
        company: String? = nil,
        location: String? = nil,
        blog: String? = nil,
        email: String? = nil,
        twitterUsername: String? = nil,
        type: String? = nil,
        hireable: Bool? = nil,
        publicRepos: Int? = nil,
        publicGists: Int? = nil,
        followers: Int? = nil,
        following: Int? = nil,
        createdAt: String? = nil,
        updatedAt: String? = nil
    ) {
        self.id = id
        self.login = login
        self.name = name
        self.avatarUrl = avatarUrl
        self.htmlUrl = htmlUrl
        self.url = url
        self.bio = bio
        self.company = company
        self.location = location
        self.blog = blog
        self.email = email
        self.twitterUsername = twitterUsername
        self.type = type
        self.hireable = hireable
        self.publicRepos = publicRepos
        self.publicGists = publicGists
        self.followers = followers
        self.following = following
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case login
        case name
        case avatarUrl = "avatar_url"
        case htmlUrl = "html_url"
        case url
        case bio
        case company
        case location
        case blog
        case email
        case twitterUsername = "twitter_username"
        case type
        case hireable
        case publicRepos = "public_repos"
        case publicGists = "public_gists"
        case followers
        case following
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}
