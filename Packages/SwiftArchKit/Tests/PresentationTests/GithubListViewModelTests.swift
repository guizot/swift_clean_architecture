import Domain
import Foundation
import Presentation
import Testing

@Suite("GithubListViewModel")
@MainActor
struct GithubListViewModelTests {
    private func makeUser(id: Int, login: String) -> GithubUser {
        GithubUser(
            id: id,
            login: login,
            avatarUrl: "https://avatars.githubusercontent.com/u/\(id)",
            htmlUrl: "https://github.com/\(login)"
        )
    }

    @Test("loads default followers:>10000 query on initial load")
    func loadsDefaultQueryOnInitialLoad() async {
        let repo = MockGithubRepository()
        let user1 = makeUser(id: 1, login: "torvalds")
        let user2 = makeUser(id: 2, login: "octocat")

        repo.setSearchHandler { _, page, pageSize in
            GithubSearchPage(
                items: [user1, user2],
                totalCount: 2,
                page: page,
                pageSize: pageSize,
                hasMore: false
            )
        }

        let vm = GithubListViewModel(
            searchUsers: SearchGithubUsersUseCase(repository: repo),
            debounceDuration: .milliseconds(20)
        )

        await vm.loadInitial()

        #expect(repo.searchCalls.count == 1)
        #expect(repo.searchCalls[0].query == GithubSearchPolicy.defaultQuery)
        #expect(repo.searchCalls[0].page == 1)
        #expect(vm.items == [user1, user2])
        #expect(vm.totalCount == 2)
        #expect(vm.currentPage == 1)
        #expect(vm.hasMore == false)
        #expect(vm.isInitialLoading == false)
        #expect(vm.initialError == nil)
        #expect(vm.shareText(for: user1) == "GITHUB: torvalds - URL: https://github.com/torvalds")
    }

    @Test("debounces search input, enforces distinct-until-changed, and resets on closeSearch")
    func debouncesSearchAndResetsOnClose() async {
        let repo = MockGithubRepository()
        let defaultUser = makeUser(id: 1, login: "defaultUser")
        let swiftUser = makeUser(id: 2, login: "swiftlang")

        repo.setSearchHandler { query, page, pageSize in
            if query == "swift" {
                return GithubSearchPage(
                    items: [swiftUser],
                    totalCount: 1,
                    page: page,
                    pageSize: pageSize,
                    hasMore: false
                )
            }
            return GithubSearchPage(
                items: [defaultUser],
                totalCount: 1,
                page: page,
                pageSize: pageSize,
                hasMore: false
            )
        }

        let vm = GithubListViewModel(
            searchUsers: SearchGithubUsersUseCase(repository: repo),
            debounceDuration: .milliseconds(20)
        )

        await vm.loadInitial()
        #expect(repo.searchCalls.count == 1)

        vm.openSearch()
        #expect(vm.isSearchOpen == true)

        // Rapid edits cancel previous debounce tasks; only "swift" executes.
        vm.updateSearchText("s")
        vm.updateSearchText("sw")
        vm.updateSearchText("  swift  ")

        let searched = await waitUntil { repo.searchCalls.count == 2 && vm.items == [swiftUser] }
        #expect(searched)
        #expect(repo.searchCalls[1].query == "swift")

        // Distinct-until-changed on trimmed query must not fire another request.
        vm.updateSearchText("swift")
        try? await Task.sleep(for: .milliseconds(45))
        #expect(repo.searchCalls.count == 2)

        // Closing search clears query and reloads default query.
        vm.closeSearch()
        #expect(vm.isSearchOpen == false)
        #expect(vm.searchText.isEmpty)

        let reset = await waitUntil { repo.searchCalls.count == 3 && vm.items == [defaultUser] }
        #expect(reset)
        #expect(repo.searchCalls[2].query == GithubSearchPolicy.defaultQuery)
    }

    @Test("paginates on last item and deduplicates overlapping user IDs")
    func paginatesAndDeduplicatesById() async {
        let repo = MockGithubRepository()
        let user1 = makeUser(id: 1, login: "alice")
        let user2 = makeUser(id: 2, login: "bob")
        let user3 = makeUser(id: 3, login: "charlie")

        repo.setSearchHandler { _, page, pageSize in
            if page == 1 {
                return GithubSearchPage(
                    items: [user1, user2],
                    totalCount: 3,
                    page: 1,
                    pageSize: pageSize,
                    hasMore: true
                )
            }
            // Page 2 includes duplicate user2 and new user3
            return GithubSearchPage(
                items: [user2, user3],
                totalCount: 3,
                page: 2,
                pageSize: pageSize,
                hasMore: false
            )
        }

        let vm = GithubListViewModel(
            searchUsers: SearchGithubUsersUseCase(repository: repo),
            pageSize: 2,
            debounceDuration: .milliseconds(20)
        )

        await vm.loadInitial()
        #expect(vm.items == [user1, user2])
        #expect(vm.hasMore == true)

        // Non-last item should not trigger pagination
        await vm.loadNextPageIfNeeded(currentItem: user1)
        #expect(repo.searchCalls.count == 1)

        // Last item triggers page 2 and deduplicates user2
        await vm.loadNextPageIfNeeded(currentItem: user2)
        #expect(repo.searchCalls.count == 2)
        #expect(repo.searchCalls[1].page == 2)
        #expect(vm.items == [user1, user2, user3])
        #expect(vm.currentPage == 2)
        #expect(vm.hasMore == false)
        #expect(vm.isAppending == false)
    }

    @Test("handles initial error + retry and append error + retry")
    func handlesInitialAndAppendErrorsWithRetry() async {
        let repo = MockGithubRepository()
        let user1 = makeUser(id: 1, login: "alice")
        let user2 = makeUser(id: 2, login: "bob")
        let user3 = makeUser(id: 3, login: "charlie")

        final class Counter: @unchecked Sendable {
            private let lock = NSLock()
            var value = 0
            func next() -> Int {
                lock.withLock {
                    value += 1
                    return value
                }
            }
        }
        let counter = Counter()

        repo.setSearchHandler { _, page, pageSize throws(GithubError) in
            let attempt = counter.next()
            switch attempt {
            case 1:
                throw .httpStatus(403, context: "GitHub search failed")
            case 2:
                return GithubSearchPage(
                    items: [user1, user2],
                    totalCount: 3,
                    page: page,
                    pageSize: pageSize,
                    hasMore: true
                )
            case 3:
                throw .network("Connection lost")
            default:
                return GithubSearchPage(
                    items: [user3],
                    totalCount: 3,
                    page: page,
                    pageSize: pageSize,
                    hasMore: false
                )
            }
        }

        let vm = GithubListViewModel(
            searchUsers: SearchGithubUsersUseCase(repository: repo),
            pageSize: 2,
            debounceDuration: .milliseconds(20)
        )

        // Attempt 1 fails initial load
        await vm.loadInitial()
        #expect(vm.items.isEmpty)
        #expect(vm.initialError == "GitHub search failed (HTTP 403)")

        // Attempt 2 retries initial load and succeeds
        await vm.retryInitial()
        #expect(vm.initialError == nil)
        #expect(vm.items == [user1, user2])
        #expect(vm.hasMore == true)

        // Attempt 3 fails pagination append
        await vm.loadNextPageIfNeeded(currentItem: user2)
        #expect(vm.appendError == "Connection lost")
        #expect(vm.items == [user1, user2])

        // Attempt 4 retries append and succeeds
        await vm.retryAppend()
        #expect(vm.appendError == nil)
        #expect(vm.items == [user1, user2, user3])
        #expect(vm.hasMore == false)
    }
}
