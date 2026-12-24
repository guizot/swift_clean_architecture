import Domain
import Foundation
import Testing

@Suite("GithubSearchPolicy")
struct GithubSearchPolicyTests {
    @Test("Constants match unified GitHub search contract")
    func policyConstants() {
        #expect(GithubSearchPolicy.defaultQuery == "followers:>10000")
        #expect(GithubSearchPolicy.defaultPageSize == 10)
        #expect(GithubSearchPolicy.maxSearchResults == 1000)
    }

    @Test(
        "Blank and whitespace queries normalize to defaultQuery",
        arguments: [
            "",
            " ",
            "    ",
            "\t\n  \r\n",
        ])
    func normalizeBlankQueries(raw: String) {
        #expect(GithubSearchPolicy.normalizeQuery(raw) == GithubSearchPolicy.defaultQuery)
    }

    @Test(
        "Non-blank queries are trimmed without altering inner content",
        arguments: [
            ("octocat", "octocat"),
            ("  octocat  ", "octocat"),
            ("\n torvalds \t", "torvalds"),
            ("  swift lang  ", "swift lang"),
        ])
    func normalizeNonBlankQueries(raw: String, expected: String) {
        #expect(GithubSearchPolicy.normalizeQuery(raw) == expected)
    }

    @Test("nextPage returns next page when full page loaded and below total & cap")
    func nextPageAvailable() {
        let next = GithubSearchPolicy.nextPage(
            currentPage: 1,
            lastPageCount: 10,
            loadedCount: 10,
            totalCount: 100
        )
        #expect(next == 2)

        let customPageSizeNext = GithubSearchPolicy.nextPage(
            currentPage: 3,
            lastPageCount: 25,
            loadedCount: 75,
            totalCount: 200,
            pageSize: 25
        )
        #expect(customPageSizeNext == 4)
    }

    @Test("nextPage returns nil when last page has fewer items than pageSize", arguments: [0, 1, 9])
    func nextPageStopsOnShortPage(lastPageCount: Int) {
        let next = GithubSearchPolicy.nextPage(
            currentPage: 1,
            lastPageCount: lastPageCount,
            loadedCount: lastPageCount,
            totalCount: 500,
            pageSize: 10
        )
        #expect(next == nil)
    }

    @Test("nextPage returns nil when loadedCount reaches or exceeds totalCount")
    func nextPageStopsAtTotalCount() {
        #expect(
            GithubSearchPolicy.nextPage(
                currentPage: 2,
                lastPageCount: 10,
                loadedCount: 20,
                totalCount: 20
            ) == nil
        )
        #expect(
            GithubSearchPolicy.nextPage(
                currentPage: 2,
                lastPageCount: 10,
                loadedCount: 25,
                totalCount: 20
            ) == nil
        )
    }

    @Test("nextPage enforces GitHub 1000 search result cap")
    func nextPageEnforcesMaxSearchResultsCap() {
        #expect(
            GithubSearchPolicy.nextPage(
                currentPage: 99,
                lastPageCount: 10,
                loadedCount: 990,
                totalCount: 50_000
            ) == 100
        )
        #expect(
            GithubSearchPolicy.nextPage(
                currentPage: 100,
                lastPageCount: 10,
                loadedCount: 1000,
                totalCount: 50_000
            ) == nil
        )
        #expect(
            GithubSearchPolicy.nextPage(
                currentPage: 101,
                lastPageCount: 10,
                loadedCount: 1010,
                totalCount: 50_000
            ) == nil
        )
    }

    @Test("nextPage returns nil for non-positive pageSize")
    func nextPageHandlesInvalidPageSize() {
        #expect(
            GithubSearchPolicy.nextPage(
                currentPage: 1,
                lastPageCount: 0,
                loadedCount: 0,
                totalCount: 100,
                pageSize: 0
            ) == nil
        )
        #expect(
            GithubSearchPolicy.nextPage(
                currentPage: 1,
                lastPageCount: 10,
                loadedCount: 10,
                totalCount: 100,
                pageSize: -5
            ) == nil
        )
    }

    @Test("shareText matches exact cross-platform format")
    func shareTextFormat() {
        let text = GithubSearchPolicy.shareText(
            login: "octocat",
            htmlUrl: "https://github.com/octocat"
        )
        #expect(text == "GITHUB: octocat - URL: https://github.com/octocat")
    }

    @Test(
        "normalizeExternalURL trims and preserves existing schemes or prepends https://",
        arguments: [
            ("https://github.com/octocat", "https://github.com/octocat"),
            ("  http://example.com/blog  ", "http://example.com/blog"),
            ("HTTPS://Swift.org/docs", "HTTPS://Swift.org/docs"),
            ("github.com/octocat", "https://github.com/octocat"),
            ("  example.com:8080/profile?tab=1  ", "https://example.com:8080/profile?tab=1"),
            ("//cdn.example.com/page", "https://cdn.example.com/page"),
        ])
    func normalizeValidExternalURLs(raw: String, expected: String) {
        let url = GithubSearchPolicy.normalizeExternalURL(raw)
        #expect(url?.absoluteString == expected)
    }

    @Test(
        "normalizeExternalURL returns nil for blank or malformed URLs",
        arguments: [
            "",
            "   \n\t  ",
            "https://",
            "http://",
            "not a valid url",
        ])
    func normalizeInvalidExternalURLs(raw: String) {
        #expect(GithubSearchPolicy.normalizeExternalURL(raw) == nil)
    }
}
