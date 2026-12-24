import Data
import Domain
import Foundation
import Testing

@Suite("SwiftDataGithubLocalDataSource")
struct SwiftDataGithubLocalDataSourceTests {
    private static func makeLocalDataSource() throws -> SwiftDataGithubLocalDataSource {
        let container = try SwiftDataGithubLocalDataSource.makeContainer(inMemory: true)
        return SwiftDataGithubLocalDataSource(modelContainer: container)
    }

    @Test("upserts by id and returns favorites sorted by createdAt descending")
    func upsertAndCreatedAtDescendingOrdering() async throws {
        let local = try Self.makeLocalDataSource()

        let older = FavoriteGithubUser(
            id: 1,
            login: "older",
            avatarUrl: "https://example.com/1.png",
            htmlUrl: "https://github.com/older",
            createdAt: Date(timeIntervalSince1970: 1_000)
        )
        let newer = FavoriteGithubUser(
            id: 2,
            login: "newer",
            avatarUrl: "https://example.com/2.png",
            htmlUrl: "https://github.com/newer",
            createdAt: Date(timeIntervalSince1970: 2_000)
        )

        try await local.saveFavorite(older)
        try await local.saveFavorite(newer)

        let initial = try await local.getFavorites()
        #expect(initial.map(\.id) == [2, 1])

        // Upsert id 1 with newer timestamp and updated metadata
        let updatedOlder = FavoriteGithubUser(
            id: 1,
            login: "older-updated",
            avatarUrl: "https://example.com/1-new.png",
            htmlUrl: "https://github.com/older-updated",
            createdAt: Date(timeIntervalSince1970: 3_000)
        )
        try await local.saveFavorite(updatedOlder)

        let afterUpsert = try await local.getFavorites()
        #expect(afterUpsert.count == 2)
        #expect(afterUpsert.map(\.id) == [1, 2])
        #expect(afterUpsert[0].login == "older-updated")
        #expect(afterUpsert[0].avatarUrl == "https://example.com/1-new.png")
    }

    @Test("supports delete and restore")
    func deleteAndRestore() async throws {
        let local = try Self.makeLocalDataSource()
        let user = FavoriteGithubUser(
            id: 10,
            login: "torvalds",
            avatarUrl: "https://example.com/torvalds.png",
            htmlUrl: "https://github.com/torvalds",
            createdAt: Date(timeIntervalSince1970: 5_000)
        )

        try await local.saveFavorite(user)
        #expect(try await local.getFavorites().count == 1)

        try await local.deleteFavorite(id: 10)
        #expect(try await local.getFavorites().isEmpty)

        // Restore deleted favorite
        try await local.saveFavorite(user)
        let restored = try await local.getFavorites()
        #expect(restored == [user])
    }

    @Test("observeIsFavorite matches login case-insensitively and emits on save and delete")
    func observeIsFavoriteCaseInsensitive() async throws {
        let local = try Self.makeLocalDataSource()
        let stream = local.observeIsFavorite(login: "octocat")
        var iterator = stream.makeAsyncIterator()

        let first = await iterator.next()
        #expect(first == false)

        let user = FavoriteGithubUser(
            id: 583231,
            login: "OctoCat",
            avatarUrl: "https://example.com/octo.png",
            htmlUrl: "https://github.com/OctoCat",
            createdAt: Date(timeIntervalSince1970: 1_500)
        )
        try await local.saveFavorite(user)

        let second = await iterator.next()
        #expect(second == true)

        try await local.deleteFavorite(id: 583231)

        let third = await iterator.next()
        #expect(third == false)
    }

    @Test("observeFavorites emits initial snapshot and updates reactively on save and delete")
    func observeFavoritesReactiveStream() async throws {
        let local = try Self.makeLocalDataSource()
        let stream = local.observeFavorites()
        var iterator = stream.makeAsyncIterator()

        let initial = await iterator.next()
        #expect(initial == [])

        let firstUser = FavoriteGithubUser(
            id: 1,
            login: "alice",
            avatarUrl: "https://example.com/a.png",
            htmlUrl: "https://github.com/alice",
            createdAt: Date(timeIntervalSince1970: 100)
        )
        let secondUser = FavoriteGithubUser(
            id: 2,
            login: "bob",
            avatarUrl: "https://example.com/b.png",
            htmlUrl: "https://github.com/bob",
            createdAt: Date(timeIntervalSince1970: 200)
        )

        try await local.saveFavorite(firstUser)
        let afterFirstSave = await iterator.next()
        #expect(afterFirstSave == [firstUser])

        try await local.saveFavorite(secondUser)
        let afterSecondSave = await iterator.next()
        #expect(afterSecondSave == [secondUser, firstUser])

        try await local.deleteFavorite(id: 2)
        let afterDelete = await iterator.next()
        #expect(afterDelete == [firstUser])
    }
}
