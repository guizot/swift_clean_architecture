import Data
import Domain
import Foundation
import Testing

@Suite("GithubRequestBuilder")
struct GithubRequestBuilderTests {
    @Test("builds searchUsersRequest with query params, headers, and timeout")
    func searchUsersRequestParametersAndHeaders() throws {
        let builder = GithubRequestBuilder(
            tokenProvider: StaticTokenProvider(nil),
            timeoutInterval: 10
        )

        let request = try builder.searchUsersRequest(
            query: "followers:>10000",
            page: 2,
            pageSize: 10
        )

        #expect(request.httpMethod == "GET")
        #expect(request.timeoutInterval == 10)
        #expect(request.value(forHTTPHeaderField: "Accept") == "application/vnd.github+json")
        #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")
        #expect(request.value(forHTTPHeaderField: "Authorization") == nil)

        let url = try #require(request.url)
        let components = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false))
        #expect(components.scheme == "https")
        #expect(components.host == "api.github.com")
        #expect(components.path == "/search/users")
        #expect(
            components.queryItems == [
                URLQueryItem(name: "q", value: "followers:>10000"),
                URLQueryItem(name: "per_page", value: "10"),
                URLQueryItem(name: "page", value: "2"),
            ])
    }

    @Test("percent-encodes username in userDetailRequest path")
    func userDetailRequestPercentEncoding() throws {
        let builder = GithubRequestBuilder(
            baseURL: URL(string: "https://api.github.com/")!
        )

        let request = try builder.userDetailRequest(username: "octo cat/dev?x#1")
        let url = try #require(request.url)

        #expect(url.absoluteString == "https://api.github.com/users/octo%20cat%2Fdev%3Fx%231")
        #expect(request.value(forHTTPHeaderField: "Accept") == "application/vnd.github+json")
        #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")
    }

    @Test("throws missingUsername when username is blank")
    func userDetailRequestBlankUsernameThrows() {
        let builder = GithubRequestBuilder()

        #expect(throws: GithubError.missingUsername) {
            _ = try builder.userDetailRequest(username: "   \n ")
        }
    }

    @Test("omits Authorization header when token is nil, empty, whitespace, or placeholder")
    func omitsAuthorizationForEmptyTokens() throws {
        let candidates: [String?] = [nil, "", "   ", "\n\t", "$(GITHUB_TOKEN)"]

        for token in candidates {
            let builder = GithubRequestBuilder(tokenProvider: StaticTokenProvider(token))
            let searchRequest = try builder.searchUsersRequest(query: "swift", page: 1, pageSize: 10)
            let detailRequest = try builder.userDetailRequest(username: "octocat")

            #expect(searchRequest.value(forHTTPHeaderField: "Authorization") == nil)
            #expect(detailRequest.value(forHTTPHeaderField: "Authorization") == nil)
        }
    }

    @Test("attaches trimmed Bearer Authorization header when token is valid")
    func attachesAuthorizationWhenTokenPresent() throws {
        let builder = GithubRequestBuilder(tokenProvider: StaticTokenProvider("  ghp_secret123 \n"))
        let searchRequest = try builder.searchUsersRequest(query: "swift", page: 1, pageSize: 10)
        let detailRequest = try builder.userDetailRequest(username: "octocat")

        #expect(searchRequest.value(forHTTPHeaderField: "Authorization") == "Bearer ghp_secret123")
        #expect(detailRequest.value(forHTTPHeaderField: "Authorization") == "Bearer ghp_secret123")
    }

    @Test("CompositeTokenProvider selects first non-blank token in priority order")
    func compositeTokenProviderOrder() {
        let provider = CompositeTokenProvider(providers: [
            StaticTokenProvider("   "),
            EnvironmentTokenProvider(key: "GITHUB_TOKEN", environment: ["GITHUB_TOKEN": "$(GITHUB_TOKEN)"]),
            StaticTokenProvider("  ghp_from_fallback  "),
            StaticTokenProvider("ghp_later"),
        ])

        #expect(provider.token() == "ghp_from_fallback")
    }
}
