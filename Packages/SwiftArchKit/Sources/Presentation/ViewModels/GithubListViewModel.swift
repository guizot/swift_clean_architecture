import Domain
import Foundation
import Observation

@Observable
@MainActor
public final class GithubListViewModel {
    public private(set) var items: [GithubUser] = []
    public private(set) var isInitialLoading: Bool = false
    public private(set) var isAppending: Bool = false
    public private(set) var initialError: String?
    public private(set) var appendError: String?
    public private(set) var isSearchOpen: Bool = false
    public private(set) var searchText: String = ""
    public private(set) var hasMore: Bool = false
    public private(set) var currentPage: Int = 0
    public private(set) var totalCount: Int = 0

    private let searchUsers: SearchGithubUsersUseCase
    private let pageSize: Int
    private let debounceDuration: Duration

    private var activeQuery: String = GithubSearchPolicy.defaultQuery
    private var hasLoadedOnce: Bool = false
    private var requestGeneration: Int = 0
    private var debounceTask: Task<Void, Never>?
    private var reloadTask: Task<Void, Never>?

    public init(
        searchUsers: SearchGithubUsersUseCase,
        pageSize: Int = GithubSearchPolicy.defaultPageSize,
        debounceDuration: Duration = .milliseconds(500)
    ) {
        self.searchUsers = searchUsers
        self.pageSize = pageSize
        self.debounceDuration = debounceDuration
    }

    public func loadInitialIfNeeded() async {
        guard !hasLoadedOnce, !isInitialLoading else { return }
        await loadInitial()
    }

    public func loadInitial() async {
        requestGeneration += 1
        let generation = requestGeneration

        isInitialLoading = true
        isAppending = false
        initialError = nil
        appendError = nil

        do {
            let page = try await searchUsers(
                query: activeQuery,
                page: 1,
                pageSize: pageSize
            )
            guard generation == requestGeneration, !Task.isCancelled else { return }

            let uniqueItems = deduplicated(page.items)
            items = uniqueItems
            currentPage = page.page
            totalCount = page.totalCount
            hasMore = computeHasMore(
                page: page,
                loadedCount: uniqueItems.count
            )
            hasLoadedOnce = true
            isInitialLoading = false
        } catch {
            guard generation == requestGeneration, !Task.isCancelled else { return }
            initialError = error.localizedDescription
            hasLoadedOnce = true
            isInitialLoading = false
        }
    }

    public func refresh() async {
        debounceTask?.cancel()
        debounceTask = nil

        requestGeneration += 1
        let generation = requestGeneration

        if items.isEmpty {
            isInitialLoading = true
        }
        isAppending = false
        initialError = nil
        appendError = nil

        do {
            let page = try await searchUsers(
                query: activeQuery,
                page: 1,
                pageSize: pageSize
            )
            guard generation == requestGeneration, !Task.isCancelled else { return }

            let uniqueItems = deduplicated(page.items)
            items = uniqueItems
            currentPage = page.page
            totalCount = page.totalCount
            hasMore = computeHasMore(
                page: page,
                loadedCount: uniqueItems.count
            )
            hasLoadedOnce = true
            isInitialLoading = false
        } catch {
            guard generation == requestGeneration, !Task.isCancelled else { return }
            if items.isEmpty {
                initialError = error.localizedDescription
            } else {
                appendError = error.localizedDescription
            }
            hasLoadedOnce = true
            isInitialLoading = false
        }
    }

    public func loadNextPageIfNeeded(currentItem: GithubUser) async {
        guard
            !isInitialLoading,
            !isAppending,
            hasMore,
            initialError == nil,
            appendError == nil,
            items.last?.id == currentItem.id
        else {
            return
        }
        await loadNextPage()
    }

    public func retryInitial() async {
        await loadInitial()
    }

    public func retryAppend() async {
        guard !isInitialLoading, !isAppending, hasMore else { return }
        appendError = nil
        await loadNextPage()
    }

    public func openSearch() {
        isSearchOpen = true
    }

    public func closeSearch() {
        debounceTask?.cancel()
        debounceTask = nil
        isSearchOpen = false
        searchText = ""

        if activeQuery != GithubSearchPolicy.defaultQuery {
            activeQuery = GithubSearchPolicy.defaultQuery
            resetListForNewQuery()
            reloadTask?.cancel()
            reloadTask = Task { [weak self] in
                await self?.loadInitial()
            }
        }
    }

    public func updateSearchText(_ text: String) {
        searchText = text
        debounceTask?.cancel()

        let normalized = GithubSearchPolicy.normalizeQuery(text)
        let delay = debounceDuration

        debounceTask = Task { [weak self] in
            do {
                try await Task.sleep(for: delay)
            } catch {
                return
            }

            guard let self, !Task.isCancelled else { return }
            guard normalized != self.activeQuery else { return }

            self.activeQuery = normalized
            self.resetListForNewQuery()
            await self.loadInitial()
        }
    }

    public func clearSearchText() {
        updateSearchText("")
    }

    public func shareText(for user: GithubUser) -> String {
        GithubSearchPolicy.shareText(login: user.login, htmlUrl: user.htmlUrl)
    }

    public func cancelPendingTasks() {
        debounceTask?.cancel()
        debounceTask = nil
        reloadTask?.cancel()
        reloadTask = nil
    }

    // MARK: - Private Helpers

    private func loadNextPage() async {
        let generation = requestGeneration
        let nextPageNumber = max(currentPage + 1, 2)

        isAppending = true
        appendError = nil

        do {
            let page = try await searchUsers(
                query: activeQuery,
                page: nextPageNumber,
                pageSize: pageSize
            )
            guard generation == requestGeneration, !Task.isCancelled else { return }

            var seen = Set(items.map(\.id))
            var merged = items
            merged.reserveCapacity(items.count + page.items.count)
            for user in page.items where seen.insert(user.id).inserted {
                merged.append(user)
            }

            items = merged
            currentPage = page.page
            totalCount = page.totalCount
            hasMore = computeHasMore(
                page: page,
                loadedCount: merged.count
            )
            isAppending = false
        } catch {
            guard generation == requestGeneration, !Task.isCancelled else { return }
            appendError = error.localizedDescription
            isAppending = false
        }
    }

    private func resetListForNewQuery() {
        items = []
        currentPage = 0
        totalCount = 0
        hasMore = false
        initialError = nil
        appendError = nil
        isAppending = false
    }

    private func computeHasMore(
        page: GithubSearchPage,
        loadedCount: Int
    ) -> Bool {
        guard page.hasMore else { return false }
        return GithubSearchPolicy.nextPage(
            currentPage: page.page,
            lastPageCount: page.items.count,
            loadedCount: loadedCount,
            totalCount: page.totalCount,
            pageSize: page.pageSize
        ) != nil
    }

    private func deduplicated(_ users: [GithubUser]) -> [GithubUser] {
        var seen = Set<Int>()
        return users.filter { seen.insert($0.id).inserted }
    }
}
