import Domain
import Foundation
import Synchronization

final class MockGithubRepository: GithubRepository, Sendable {
    struct SearchCall: Equatable, Sendable {
        let query: String
        let page: Int
        let pageSize: Int
    }

    struct State: Sendable {
        var searchCalls: [SearchCall] = []
        var searchResult: Result<GithubSearchPage, GithubError> = .success(
            GithubSearchPage(items: [], totalCount: 0, page: 1, pageSize: 10, hasMore: false)
        )

        var detailCalls: [String] = []
        var detailResult: Result<GithubUserDetail, GithubError> = .failure(.missingUsername)

        var favoritesSnapshot: [FavoriteGithubUser] = []
        var getFavoritesResult: Result<[FavoriteGithubUser], GithubError> = .success([])

        var observedFavoriteLogins: [String] = []
        var isFavoriteEmissions: [Bool] = [false]

        var savedFavorites: [FavoriteGithubUser] = []
        var saveFavoriteError: GithubError?

        var deletedFavoriteIds: [Int] = []
        var deleteFavoriteError: GithubError?
    }

    let state = Mutex(State())

    func searchUsers(query: String, page: Int, pageSize: Int) async throws(GithubError) -> GithubSearchPage {
        let result = state.withLock { state -> Result<GithubSearchPage, GithubError> in
            state.searchCalls.append(SearchCall(query: query, page: page, pageSize: pageSize))
            return state.searchResult
        }
        return try result.get()
    }

    func getUserDetail(username: String) async throws(GithubError) -> GithubUserDetail {
        let result = state.withLock { state -> Result<GithubUserDetail, GithubError> in
            state.detailCalls.append(username)
            return state.detailResult
        }
        return try result.get()
    }

    func observeFavorites() -> AsyncStream<[FavoriteGithubUser]> {
        let snapshot = state.withLock { $0.favoritesSnapshot }
        return AsyncStream { continuation in
            continuation.yield(snapshot)
            continuation.finish()
        }
    }

    func getFavorites() async throws(GithubError) -> [FavoriteGithubUser] {
        let result = state.withLock { $0.getFavoritesResult }
        return try result.get()
    }

    func observeIsFavorite(login: String) -> AsyncStream<Bool> {
        let emissions = state.withLock { state -> [Bool] in
            state.observedFavoriteLogins.append(login)
            return state.isFavoriteEmissions
        }
        return AsyncStream { continuation in
            for value in emissions {
                continuation.yield(value)
            }
            continuation.finish()
        }
    }

    func saveFavorite(_ user: FavoriteGithubUser) async throws(GithubError) {
        let error = state.withLock { state -> GithubError? in
            if let error = state.saveFavoriteError {
                return error
            }
            state.savedFavorites.append(user)
            return nil
        }
        if let error {
            throw error
        }
    }

    func deleteFavorite(id: Int) async throws(GithubError) {
        let error = state.withLock { state -> GithubError? in
            if let error = state.deleteFavoriteError {
                return error
            }
            state.deletedFavoriteIds.append(id)
            return nil
        }
        if let error {
            throw error
        }
    }
}

final class MockSettingsRepository: SettingsRepository, Sendable {
    struct State: Sendable {
        var settings: AppSettings = AppSettings()
        var savedThemeModes: [AppThemeMode] = []
        var savedAccents: [AppAccent] = []
        var savedFonts: [AppFont] = []
    }

    let state = Mutex(State())

    func loadSettings() -> AppSettings {
        state.withLock { $0.settings }
    }

    func saveThemeMode(_ mode: AppThemeMode) {
        state.withLock { state in
            state.settings.themeMode = mode
            state.savedThemeModes.append(mode)
        }
    }

    func saveAccent(_ accent: AppAccent) {
        state.withLock { state in
            state.settings.accent = accent
            state.savedAccents.append(accent)
        }
    }

    func saveFont(_ font: AppFont) {
        state.withLock { state in
            state.settings.font = font
            state.savedFonts.append(font)
        }
    }
}
