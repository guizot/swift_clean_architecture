import Data
import Domain
import Foundation
import Testing

private struct StubHTTPClient: HTTPClient, Sendable {
    let handler: @Sendable (URLRequest) async throws -> (Data, HTTPURLResponse)

    func data(for request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        try await handler(request)
    }
}

private enum SampleTransportError: LocalizedError {
    case offline

    var errorDescription: String? {
        "The Internet connection appears to be offline."
    }
}

@Suite("GithubRemoteDataSource & GithubDTOMapper")
struct GithubRemoteDataSourceTests {
    private static func makeHTTPResponse(url: URL, statusCode: Int) throws -> HTTPURLResponse {
        try #require(
            HTTPURLResponse(
                url: url,
                statusCode: statusCode,
                httpVersion: "HTTP/1.1",
                headerFields: nil
            )
        )
    }

    @Test("decodes 200 OK search response and maps DTO fields including htmlUrl fallback")
    func searchUsers200AndMapping() async throws {
        let payload = """
            {
              "total_count": 42,
              "incomplete_results": false,
              "items": [
                {
                  "id": 1,
                  "login": "octocat",
                  "avatar_url": " https://avatars.githubusercontent.com/u/1 ",
                  "html_url": "https://github.com/octocat",
                  "url": "https://api.github.com/users/octocat",
                  "type": "Organization"
                },
                {
                  "id": 2,
                  "login": "fallback-user",
                  "avatar_url": "   ",
                  "html_url": "   ",
                  "url": "https://api.github.com/users/fallback-user",
                  "type": null
                }
              ]
            }
            """

        let client = StubHTTPClient { request in
            let url = try #require(request.url)
            let response = try Self.makeHTTPResponse(url: url, statusCode: 200)
            return (Data(payload.utf8), response)
        }

        let dataSource = DefaultGithubRemoteDataSource(httpClient: client)
        let dto = try await dataSource.searchUsers(query: "octocat", page: 1, pageSize: 10)

        #expect(dto.totalCount == 42)
        #expect(dto.incompleteResults == false)

        let mapped = (dto.items ?? []).map(GithubDTOMapper.mapUser)
        #expect(mapped.count == 2)

        #expect(
            mapped[0]
                == GithubUser(
                    id: 1,
                    login: "octocat",
                    avatarUrl: "https://avatars.githubusercontent.com/u/1",
                    htmlUrl: "https://github.com/octocat",
                    type: "Organization"
                ))

        #expect(
            mapped[1]
                == GithubUser(
                    id: 2,
                    login: "fallback-user",
                    avatarUrl: "",
                    htmlUrl: "https://api.github.com/users/fallback-user",
                    type: "User"
                ))
    }

    @Test("decodes 200 OK user detail and normalizes blank strings, defaults, and htmlUrl fallback")
    func userDetail200AndMapping() async throws {
        let payload = """
            {
              "id": 583231,
              "login": "octocat",
              "name": "  The Octocat  ",
              "avatar_url": "https://avatars.githubusercontent.com/u/583231",
              "html_url": null,
              "url": "https://api.github.com/users/octocat",
              "bio": "   ",
              "company": " @github ",
              "location": "",
              "blog": " https://github.blog ",
              "email": "\\n\\t",
              "twitter_username": "  octocat  ",
              "type": "  ",
              "public_repos": null,
              "public_gists": 8,
              "followers": null,
              "following": 9,
              "created_at": "2011-01-25T18:44:36Z"
            }
            """

        let client = StubHTTPClient { request in
            let url = try #require(request.url)
            let response = try Self.makeHTTPResponse(url: url, statusCode: 200)
            return (Data(payload.utf8), response)
        }

        let dataSource = DefaultGithubRemoteDataSource(httpClient: client)
        let dto = try await dataSource.getUserDetail(username: "octocat")
        let detail = GithubDTOMapper.mapUserDetail(dto)

        #expect(
            detail
                == GithubUserDetail(
                    id: 583231,
                    login: "octocat",
                    name: "The Octocat",
                    avatarUrl: "https://avatars.githubusercontent.com/u/583231",
                    htmlUrl: "https://api.github.com/users/octocat",
                    bio: nil,
                    company: "@github",
                    location: nil,
                    blog: "https://github.blog",
                    email: nil,
                    twitterUsername: "octocat",
                    type: "User",
                    publicRepos: 0,
                    publicGists: 8,
                    followers: 0,
                    following: 9,
                    createdAt: "2011-01-25T18:44:36Z"
                ))
    }

    @Test("propagates HTTP 403 error for search")
    func searchUsersHttp403() async {
        let client = StubHTTPClient { request in
            let url = try #require(request.url)
            let response = try Self.makeHTTPResponse(url: url, statusCode: 403)
            return (Data("{\"message\":\"API rate limit exceeded\"}".utf8), response)
        }

        let dataSource = DefaultGithubRemoteDataSource(httpClient: client)

        await #expect(throws: GithubError.httpStatus(403, context: "GitHub search failed")) {
            _ = try await dataSource.searchUsers(query: "followers:>10000", page: 1, pageSize: 10)
        }
    }

    @Test("propagates HTTP 404 error for user detail")
    func userDetailHttp404() async {
        let client = StubHTTPClient { request in
            let url = try #require(request.url)
            let response = try Self.makeHTTPResponse(url: url, statusCode: 404)
            return (Data("{\"message\":\"Not Found\"}".utf8), response)
        }

        let dataSource = DefaultGithubRemoteDataSource(httpClient: client)

        await #expect(throws: GithubError.httpStatus(404, context: "Failed to load user 'ghost'")) {
            _ = try await dataSource.getUserDetail(username: "ghost")
        }
    }

    @Test("maps malformed JSON to GithubError.decoding")
    func decodingErrorPropagation() async {
        let client = StubHTTPClient { request in
            let url = try #require(request.url)
            let response = try Self.makeHTTPResponse(url: url, statusCode: 200)
            return (Data("{ invalid json".utf8), response)
        }

        let dataSource = DefaultGithubRemoteDataSource(httpClient: client)

        do {
            _ = try await dataSource.searchUsers(query: "swift", page: 1, pageSize: 10)
            Issue.record("Expected GithubError.decoding to be thrown")
        } catch {
            if case .decoding = error {
                // Expected
            } else {
                Issue.record("Expected .decoding error, got \(error)")
            }
        }
    }

    @Test("maps transport errors to GithubError.network")
    func networkErrorPropagation() async {
        let client = StubHTTPClient { _ in
            throw SampleTransportError.offline
        }

        let dataSource = DefaultGithubRemoteDataSource(httpClient: client)

        await #expect(throws: GithubError.network("The Internet connection appears to be offline.")) {
            _ = try await dataSource.getUserDetail(username: "octocat")
        }
    }
}
