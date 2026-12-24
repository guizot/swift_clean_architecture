import Domain
import Foundation

final class MockGithubRepository: GithubRepository, @unchecked Sendable {
    struct SearchCall: Equatable, Sendable {
        let query: String
        let page: Int
        let pageSize: Int
    }

    private let lock = NSLock()
    private var _searchCalls: [SearchCall] = []
    private var _detailCalls: [String] = []
    private var _favorites: [FavoriteGithubUser] = []
    private var _searchHandler: (@Sendable (String, Int, Int) async throws(GithubError) -> GithubSearchPage)?
    private var _detailHandler: (@Sendable (String) async throws(GithubError) -> GithubUserDetail)?
    private var _getFavoritesError: GithubError?
    private var _saveFavoriteError: GithubError?
    private var _deleteFavoriteError: GithubError?

    private var favoritesContinuations: [UUID: AsyncStream<[FavoriteGithubUser]>.Continuation] = [:]
    private var isFavoriteContinuations: [UUID: (login: String, continuation: AsyncStream<Bool>.Continuation)] = [:]

    init(initialFavorites: [FavoriteGithubUser] = []) {
        self._favorites = initialFavorites.sorted { $0.createdAt > $1.createdAt }
    }

    var searchCalls: [SearchCall] {
        lock.withLock { _searchCalls }
    }

    var detailCalls: [String] {
        lock.withLock { _detailCalls }
    }

    var favoritesSnapshot: [FavoriteGithubUser] {
        lock.withLock { _favorites }
    }

    func setSearchHandler(
        _ handler: @escaping @Sendable (String, Int, Int) async throws(GithubError) -> GithubSearchPage
    ) {
        lock.withLock { _searchHandler = handler }
    }

    func setDetailHandler(
        _ handler: @escaping @Sendable (String) async throws(GithubError) -> GithubUserDetail
    ) {
        lock.withLock { _detailHandler = handler }
    }

    func setGetFavoritesError(_ error: GithubError?) {
        lock.withLock { _getFavoritesError = error }
    }

    func setSaveFavoriteError(_ error: GithubError?) {
        lock.withLock { _saveFavoriteError = error }
    }

    func setDeleteFavoriteError(_ error: GithubError?) {
        lock.withLock { _deleteFavoriteError = error }
    }

    func pushFavorites(_ users: [FavoriteGithubUser]) {
        let sorted = users.sorted { $0.createdAt > $1.createdAt }
        let (favConts, isFavConts) = lock.withLock {
            _favorites = sorted
            return (Array(favoritesContinuations.values), Array(isFavoriteContinuations.values))
        }
        for continuation in favConts {
            continuation.yield(sorted)
        }
        for entry in isFavConts {
            let isFav = sorted.contains { $0.login.lowercased() == entry.login.lowercased() }
            entry.continuation.yield(isFav)
        }
    }

    func searchUsers(
        query: String,
        page: Int,
        pageSize: Int
    ) async throws(GithubError) -> GithubSearchPage {
        let handler = lock.withLock {
            () -> (@Sendable (String, Int, Int) async throws(GithubError) -> GithubSearchPage)? in
            _searchCalls.append(SearchCall(query: query, page: page, pageSize: pageSize))
            return _searchHandler
        }

        if let handler {
            return try await handler(query, page, pageSize)
        }

        return GithubSearchPage(
            items: [],
            totalCount: 0,
            page: page,
            pageSize: pageSize,
            hasMore: false
        )
    }

    func getUserDetail(username: String) async throws(GithubError) -> GithubUserDetail {
        let handler = lock.withLock { () -> (@Sendable (String) async throws(GithubError) -> GithubUserDetail)? in
            _detailCalls.append(username)
            return _detailHandler
        }

        if let handler {
            return try await handler(username)
        }

        throw .httpStatus(404, context: "Failed to load user '\(username)'")
    }

    func observeFavorites() -> AsyncStream<[FavoriteGithubUser]> {
        let id = UUID()
        return AsyncStream { continuation in
            let current = self.lock.withLock { () -> [FavoriteGithubUser] in
                self.favoritesContinuations[id] = continuation
                return self._favorites
            }
            continuation.yield(current)
            continuation.onTermination = { [weak self] _ in
                self?.lock.withLock {
                    _ = self?.favoritesContinuations.removeValue(forKey: id)
                }
            }
        }
    }

    func getFavorites() async throws(GithubError) -> [FavoriteGithubUser] {
        let (error, items) = lock.withLock { (_getFavoritesError, _favorites) }
        if let error {
            throw error
        }
        return items
    }

    func observeIsFavorite(login: String) -> AsyncStream<Bool> {
        let id = UUID()
        return AsyncStream { continuation in
            let current = self.lock.withLock { () -> Bool in
                self.isFavoriteContinuations[id] = (login: login, continuation: continuation)
                return self._favorites.contains { $0.login.lowercased() == login.lowercased() }
            }
            continuation.yield(current)
            continuation.onTermination = { [weak self] _ in
                self?.lock.withLock {
                    _ = self?.isFavoriteContinuations.removeValue(forKey: id)
                }
            }
        }
    }

    func saveFavorite(_ user: FavoriteGithubUser) async throws(GithubError) {
        let (error, sorted, favConts, isFavConts) = lock.withLock {
            if let error = _saveFavoriteError {
                return (
                    error as GithubError?, _favorites, [AsyncStream<[FavoriteGithubUser]>.Continuation](),
                    [(login: String, continuation: AsyncStream<Bool>.Continuation)]()
                )
            }
            _favorites.removeAll { $0.id == user.id }
            _favorites.append(user)
            _favorites.sort { $0.createdAt > $1.createdAt }
            return (nil, _favorites, Array(favoritesContinuations.values), Array(isFavoriteContinuations.values))
        }

        if let error {
            throw error
        }

        for continuation in favConts {
            continuation.yield(sorted)
        }
        for entry in isFavConts {
            let isFav = sorted.contains { $0.login.lowercased() == entry.login.lowercased() }
            entry.continuation.yield(isFav)
        }
    }

    func deleteFavorite(id: Int) async throws(GithubError) {
        let (error, sorted, favConts, isFavConts) = lock.withLock {
            if let error = _deleteFavoriteError {
                return (
                    error as GithubError?, _favorites, [AsyncStream<[FavoriteGithubUser]>.Continuation](),
                    [(login: String, continuation: AsyncStream<Bool>.Continuation)]()
                )
            }
            _favorites.removeAll { $0.id == id }
            return (nil, _favorites, Array(favoritesContinuations.values), Array(isFavoriteContinuations.values))
        }

        if let error {
            throw error
        }

        for continuation in favConts {
            continuation.yield(sorted)
        }
        for entry in isFavConts {
            let isFav = sorted.contains { $0.login.lowercased() == entry.login.lowercased() }
            entry.continuation.yield(isFav)
        }
    }
}

final class MockSettingsRepository: SettingsRepository, @unchecked Sendable {
    private let lock = NSLock()
    private var _settings: AppSettings
    private var _savedThemes: [AppThemeMode] = []
    private var _savedAccents: [AppAccent] = []
    private var _savedFonts: [AppFont] = []

    init(initial: AppSettings = AppSettings()) {
        self._settings = initial
    }

    var savedThemes: [AppThemeMode] { lock.withLock { _savedThemes } }
    var savedAccents: [AppAccent] { lock.withLock { _savedAccents } }
    var savedFonts: [AppFont] { lock.withLock { _savedFonts } }

    func loadSettings() -> AppSettings {
        lock.withLock { _settings }
    }

    func saveThemeMode(_ mode: AppThemeMode) {
        lock.withLock {
            _settings.themeMode = mode
            _savedThemes.append(mode)
        }
    }

    func saveAccent(_ accent: AppAccent) {
        lock.withLock {
            _settings.accent = accent
            _savedAccents.append(accent)
        }
    }

    func saveFont(_ font: AppFont) {
        lock.withLock {
            _settings.font = font
            _savedFonts.append(font)
        }
    }
}

@MainActor
func waitUntil(
    timeout: Duration = .seconds(2),
    interval: Duration = .milliseconds(5),
    condition: @MainActor () -> Bool
) async -> Bool {
    let clock = ContinuousClock()
    let deadline = clock.now.advanced(by: timeout)
    while clock.now < deadline {
        if condition() {
            return true
        }
        try? await Task.sleep(for: interval)
    }
    return condition()
}
