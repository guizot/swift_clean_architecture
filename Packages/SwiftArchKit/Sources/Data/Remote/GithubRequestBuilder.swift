import Domain
import Foundation

public struct GithubRequestBuilder: Sendable {
    public static let defaultBaseURL = URL(string: "https://api.github.com")!

    private static let pathSegmentAllowedCharacters: CharacterSet = {
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._~")
        return allowed
    }()

    public let baseURL: URL
    public let timeoutInterval: TimeInterval
    private let tokenProvider: any TokenProvider

    public init(
        baseURL: URL = GithubRequestBuilder.defaultBaseURL,
        tokenProvider: any TokenProvider = StaticTokenProvider(nil),
        timeoutInterval: TimeInterval = 10
    ) {
        self.baseURL = baseURL
        self.tokenProvider = tokenProvider
        self.timeoutInterval = timeoutInterval
    }

    public func searchUsersRequest(
        query: String,
        page: Int,
        pageSize: Int
    ) throws(GithubError) -> URLRequest {
        guard var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false) else {
            throw .network("Invalid GitHub API base URL")
        }

        components.percentEncodedPath = joinedPath(basePath: components.percentEncodedPath, suffix: "/search/users")
        components.queryItems = [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "per_page", value: String(pageSize)),
            URLQueryItem(name: "page", value: String(page)),
        ]

        guard let url = components.url else {
            throw .network("Failed to build GitHub search URL")
        }

        return makeRequest(url: url)
    }

    public func userDetailRequest(username: String) throws(GithubError) -> URLRequest {
        let trimmedUsername = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedUsername.isEmpty else {
            throw .missingUsername
        }

        guard
            let encodedUsername = trimmedUsername.addingPercentEncoding(
                withAllowedCharacters: Self.pathSegmentAllowedCharacters
            )
        else {
            throw .network("Failed to encode GitHub username")
        }

        guard var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false) else {
            throw .network("Invalid GitHub API base URL")
        }

        components.percentEncodedPath = joinedPath(
            basePath: components.percentEncodedPath,
            suffix: "/users/\(encodedUsername)"
        )
        components.queryItems = nil

        guard let url = components.url else {
            throw .network("Failed to build GitHub user detail URL")
        }

        return makeRequest(url: url)
    }

    private func makeRequest(url: URL) -> URLRequest {
        var request = URLRequest(url: url, timeoutInterval: timeoutInterval)
        request.httpMethod = "GET"
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if let token = TokenNormalizer.normalize(tokenProvider.token()) {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        return request
    }

    private func joinedPath(basePath: String, suffix: String) -> String {
        let trimmedBase = basePath.hasSuffix("/") ? String(basePath.dropLast()) : basePath
        return trimmedBase + suffix
    }
}
