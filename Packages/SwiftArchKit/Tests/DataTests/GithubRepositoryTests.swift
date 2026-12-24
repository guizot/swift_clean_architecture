import Data
import Domain
import Foundation
import Testing

private struct StubRemoteDataSource: GithubRemoteDataSource, Sendable {
    var searchHandler: @Sendable (String, Int, Int) async throws(GithubError) -> GithubSearchResponseDTO
    var detailHandler: @Sendable (String) async throws(GithubError) -> GithubUserDetailDTO

    func searchUsers(
        query: String,
        page: Int,
        pageSize: Int
    ) async throws(GithubError) -> GithubSearchResponseDTO {
        try await searchHandler(query, page, pageSize)
    }

    func getUserDetail(username: String) async throws(GithubError) -> GithubUserDetailDTO {
        try await detailHandler(username)
    }
}

@Suite("GithubRepositoryImpl")
struct GithubRepositoryTests {
    private static func makeLocalDataSource() throws -> SwiftDataGithubLocalDataSource {
        let container = try SwiftDataGithubLocalDataSource.makeContainer(inMemory: true)
        return SwiftDataGithubLocalDataSource(modelContainer: container)
    }

    @Test("deduplicates search results by id while preserving order")
    func deduplicatesByIDPreservingOrder() async throws {
        let remote = StubRemoteDataSource(
            searchHandler: { _, _, _ in
                GithubSearchResponseDTO(
                    totalCount: 5,
                    incompleteResults: false,
                    items: [
                        GithubUserDTO(id: 2, login: "second", htmlUrl: "https://github.com/second"),
                        GithubUserDTO(id: 1, login: "first", htmlUrl: "https://github.com/first"),
                        GithubUserDTO(id: 2, login: "second-duplicate", htmlUrl: "https://github.com/second-dup"),
                        GithubUserDTO(id: 3, login: "third", url: "https://api.github.com/users/third"),
                    ]
                )
            },
            detailHandler: { _ in
                GithubUserDetailDTO(id: 1, login: "first")
            }
        )

        let repository = GithubRepositoryImpl(
            remoteDataSource: remote,
            localDataSource: try Self.makeLocalDataSource()
        )

        let page = try await repository.searchUsers(query: "swift", page: 1, pageSize: 10)
        #expect(page.items.map(\.id) == [2, 1, 3])
        #expect(page.items.map(\.login) == ["second", "first", "third"])
        #expect(page.items[2].htmlUrl == "https://api.github.com/users/third")
        #expect(page.hasMore == false)
    }

    @Test("caps hasMore at GitHub 1000 search result limit")
    func hasMoreCapsAt1000() async throws {
        let makeFullPage: @Sendable (Int, Int) -> [GithubUserDTO] = { page, size in
            let start = ((page - 1) * size) + 1
            return (start..<(start + size)).map { id in
                GithubUserDTO(id: id, login: "user-\(id)", htmlUrl: "https://github.com/user-\(id)")
            }
        }

        let remote = StubRemoteDataSource(
            searchHandler: { _, page, pageSize in
                GithubSearchResponseDTO(
                    totalCount: 5_000,
                    incompleteResults: false,
                    items: makeFullPage(page, pageSize)
                )
            },
            detailHandler: { _ in
                GithubUserDetailDTO(id: 1, login: "user-1")
            }
        )

        let repository = GithubRepositoryImpl(
            remoteDataSource: remote,
            localDataSource: try Self.makeLocalDataSource()
        )

        let page99 = try await repository.searchUsers(query: "followers:>10000", page: 99, pageSize: 10)
        #expect(page99.hasMore == true)

        let page100 = try await repository.searchUsers(query: "followers:>10000", page: 100, pageSize: 10)
        #expect(page100.hasMore == false)
    }

    @Test("delegates user detail mapping and favorites CRUD to data sources")
    func detailAndFavoritesDelegation() async throws {
        let remote = StubRemoteDataSource(
            searchHandler: { _, _, _ in GithubSearchResponseDTO(totalCount: 0, items: []) },
            detailHandler: { username in
                GithubUserDetailDTO(
                    id: 7,
                    login: username,
                    name: "  Swift Dev  ",
                    avatarUrl: "https://example.com/7.png",
                    htmlUrl: "https://github.com/\(username)",
                    bio: "   ",
                    followers: 120
                )
            }
        )

        let repository = GithubRepositoryImpl(
            remoteDataSource: remote,
            localDataSource: try Self.makeLocalDataSource()
        )

        let detail = try await repository.getUserDetail(username: "swiftdev")
        #expect(detail.name == "Swift Dev")
        #expect(detail.bio == nil)
        #expect(detail.followers == 120)

        let favorite = detail.toFavorite(createdAt: Date(timeIntervalSince1970: 9_000))
        try await repository.saveFavorite(favorite)
        #expect(try await repository.getFavorites() == [favorite])

        try await repository.deleteFavorite(id: 7)
        #expect(try await repository.getFavorites().isEmpty)
    }
}
