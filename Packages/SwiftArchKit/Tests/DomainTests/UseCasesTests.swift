import Domain
import Foundation
import Testing

@Suite("Domain Use Cases")
struct UseCasesTests {
    private func makeSampleDetail(id: Int = 1, login: String = "octocat") -> GithubUserDetail {
        GithubUserDetail(
            id: id,
            login: login,
            name: "The Octocat",
            avatarUrl: "https://avatars.githubusercontent.com/u/\(id)",
            htmlUrl: "https://github.com/\(login)",
            bio: "GitHub mascot",
            company: "@github",
            location: "San Francisco",
            blog: "https://github.blog",
            email: "octocat@github.com",
            twitterUsername: "octocat",
            type: "User",
            publicRepos: 8,
            publicGists: 8,
            followers: 15_000,
            following: 9,
            createdAt: "2011-01-25T18:44:36Z"
        )
    }

    private func makeSampleFavorite(
        id: Int = 1,
        login: String = "octocat",
        createdAt: Date = Date(timeIntervalSince1970: 1_700_000_000)
    ) -> FavoriteGithubUser {
        FavoriteGithubUser(
            id: id,
            login: login,
            avatarUrl: "https://avatars.githubusercontent.com/u/\(id)",
            htmlUrl: "https://github.com/\(login)",
            createdAt: createdAt
        )
    }

    @Test("SearchGithubUsersUseCase normalizes blank query and enforces page/pageSize >= 1")
    func searchNormalizesAndClamps() async throws {
        let repo = MockGithubRepository()
        let expectedPage = GithubSearchPage(
            items: [
                GithubUser(
                    id: 1,
                    login: "octocat",
                    avatarUrl: "https://avatars.githubusercontent.com/u/1",
                    htmlUrl: "https://github.com/octocat"
                )
            ],
            totalCount: 1,
            page: 1,
            pageSize: 1,
            hasMore: false
        )
        repo.state.withLock { $0.searchResult = .success(expectedPage) }

        let useCase = SearchGithubUsersUseCase(repository: repo)
        let result = try await useCase(query: "   \n ", page: 0, pageSize: -3)

        #expect(result == expectedPage)
        let calls = repo.state.withLock { $0.searchCalls }
        #expect(
            calls == [
                MockGithubRepository.SearchCall(
                    query: GithubSearchPolicy.defaultQuery,
                    page: 1,
                    pageSize: 1
                )
            ])
    }

    @Test("SearchGithubUsersUseCase trims non-blank query and uses default page/pageSize")
    func searchTrimsQueryAndDefaults() async throws {
        let repo = MockGithubRepository()
        let useCase = SearchGithubUsersUseCase(repository: repo)

        _ = try await useCase(query: "  swift  ")

        let calls = repo.state.withLock { $0.searchCalls }
        #expect(
            calls == [
                MockGithubRepository.SearchCall(
                    query: "swift",
                    page: 1,
                    pageSize: GithubSearchPolicy.defaultPageSize
                )
            ])
    }

    @Test("SearchGithubUsersUseCase propagates repository errors")
    func searchPropagatesError() async {
        let repo = MockGithubRepository()
        repo.state.withLock {
            $0.searchResult = .failure(.httpStatus(403, context: "GitHub search failed"))
        }

        let useCase = SearchGithubUsersUseCase(repository: repo)
        await #expect(throws: GithubError.httpStatus(403, context: "GitHub search failed")) {
            _ = try await useCase(query: "octocat")
        }
    }

    @Test("GetGithubUserDetailUseCase trims username and returns detail")
    func getUserDetailTrimsUsername() async throws {
        let repo = MockGithubRepository()
        let expected = makeSampleDetail()
        repo.state.withLock { $0.detailResult = .success(expected) }

        let useCase = GetGithubUserDetailUseCase(repository: repo)
        let detail = try await useCase(username: "  octocat \n")

        #expect(detail == expected)
        #expect(repo.state.withLock { $0.detailCalls } == ["octocat"])
    }

    @Test(
        "GetGithubUserDetailUseCase throws missingUsername for blank input without hitting repo",
        arguments: [
            "",
            "   ",
            "\n\t ",
        ])
    func getUserDetailRejectsBlankUsername(username: String) async {
        let repo = MockGithubRepository()
        let useCase = GetGithubUserDetailUseCase(repository: repo)

        await #expect(throws: GithubError.missingUsername) {
            _ = try await useCase(username: username)
        }
        #expect(repo.state.withLock { $0.detailCalls }.isEmpty)
    }

    @Test("ObserveFavoriteUsersUseCase streams repository favorites")
    func observeFavoritesStreamsValues() async {
        let repo = MockGithubRepository()
        let expected = [makeSampleFavorite(id: 1, login: "octocat"), makeSampleFavorite(id: 2, login: "torvalds")]
        repo.state.withLock { $0.favoritesSnapshot = expected }

        let useCase = ObserveFavoriteUsersUseCase(repository: repo)
        var collected: [[FavoriteGithubUser]] = []
        for await items in useCase() {
            collected.append(items)
        }

        #expect(collected == [expected])
    }

    @Test("GetFavoriteUsersUseCase fetches favorites and propagates storage errors")
    func getFavorites() async throws {
        let repo = MockGithubRepository()
        let expected = [makeSampleFavorite()]
        repo.state.withLock { $0.getFavoritesResult = .success(expected) }

        let useCase = GetFavoriteUsersUseCase(repository: repo)
        let favorites = try await useCase()
        #expect(favorites == expected)

        repo.state.withLock { $0.getFavoritesResult = .failure(.storage("Read failed")) }
        await #expect(throws: GithubError.storage("Read failed")) {
            _ = try await useCase()
        }
    }

    @Test("ObserveIsFavoriteUserUseCase trims login and handles blank login")
    func observeIsFavorite() async {
        let repo = MockGithubRepository()
        repo.state.withLock { $0.isFavoriteEmissions = [false, true] }

        let useCase = ObserveIsFavoriteUserUseCase(repository: repo)

        var values: [Bool] = []
        for await value in useCase(login: "  octocat ") {
            values.append(value)
        }
        #expect(values == [false, true])
        #expect(repo.state.withLock { $0.observedFavoriteLogins } == ["octocat"])

        var blankValues: [Bool] = []
        for await value in useCase(login: "   ") {
            blankValues.append(value)
        }
        #expect(blankValues == [false])
        #expect(repo.state.withLock { $0.observedFavoriteLogins } == ["octocat"])
    }

    @Test("ToggleFavoriteUserUseCase saves when not favorite and deletes when already favorite")
    func toggleFavorite() async throws {
        let repo = MockGithubRepository()
        let fixedDate = Date(timeIntervalSince1970: 1_700_000_000)
        let detail = makeSampleDetail(id: 99, login: "swift")
        let useCase = ToggleFavoriteUserUseCase(repository: repo, now: { fixedDate })

        let addedState = try await useCase(detail: detail, currentlyFavorite: false)
        #expect(addedState == true)
        #expect(repo.state.withLock { $0.savedFavorites } == [detail.toFavorite(createdAt: fixedDate)])
        #expect(repo.state.withLock { $0.deletedFavoriteIds }.isEmpty)

        let removedState = try await useCase(detail: detail, currentlyFavorite: true)
        #expect(removedState == false)
        #expect(repo.state.withLock { $0.deletedFavoriteIds } == [99])
    }

    @Test("ToggleFavoriteUserUseCase propagates storage errors")
    func toggleFavoritePropagatesErrors() async {
        let repo = MockGithubRepository()
        let detail = makeSampleDetail(id: 7, login: "octocat")
        let useCase = ToggleFavoriteUserUseCase(repository: repo)

        repo.state.withLock { $0.saveFavoriteError = .storage("Insert failed") }
        await #expect(throws: GithubError.storage("Insert failed")) {
            _ = try await useCase(detail: detail, currentlyFavorite: false)
        }

        repo.state.withLock { $0.deleteFavoriteError = .storage("Delete failed") }
        await #expect(throws: GithubError.storage("Delete failed")) {
            _ = try await useCase(detail: detail, currentlyFavorite: true)
        }
    }

    @Test("DeleteFavoriteUserUseCase deletes by id")
    func deleteFavorite() async throws {
        let repo = MockGithubRepository()
        let useCase = DeleteFavoriteUserUseCase(repository: repo)

        try await useCase(id: 123)
        #expect(repo.state.withLock { $0.deletedFavoriteIds } == [123])

        repo.state.withLock { $0.deleteFavoriteError = .storage("Delete error") }
        await #expect(throws: GithubError.storage("Delete error")) {
            try await useCase(id: 456)
        }
    }

    @Test("RestoreFavoriteUserUseCase re-saves exact FavoriteGithubUser")
    func restoreFavorite() async throws {
        let repo = MockGithubRepository()
        let favorite = makeSampleFavorite(
            id: 55,
            login: "restore-me",
            createdAt: Date(timeIntervalSince1970: 1_650_000_000)
        )
        let useCase = RestoreFavoriteUserUseCase(repository: repo)

        try await useCase(favorite)
        #expect(repo.state.withLock { $0.savedFavorites } == [favorite])
    }

    @Test("SettingsUseCases loads and updates theme, accent, and font")
    func settingsUseCases() {
        let repo = MockSettingsRepository()
        let useCases = SettingsUseCases(repository: repo)

        #expect(useCases.load() == AppSettings())

        useCases.setThemeMode(.dark)
        useCases.setAccent(.blue)
        useCases.setFont(.rounded)

        #expect(useCases.load() == AppSettings(themeMode: .dark, accent: .blue, font: .rounded))
        #expect(repo.state.withLock { $0.savedThemeModes } == [.dark])
        #expect(repo.state.withLock { $0.savedAccents } == [.blue])
        #expect(repo.state.withLock { $0.savedFonts } == [.rounded])
    }
}
