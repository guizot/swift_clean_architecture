import Foundation
import Presentation
import Testing

@Suite("DeepLinkParser")
struct DeepLinkParserTests {
    @Test("parses github-list route")
    func parsesGithubList() {
        #expect(DeepLinkParser.parse("swiftarch://github-list") == .githubList)
        #expect(DeepLinkParser.parse("SWIFTARCH://GITHUB-LIST/") == .githubList)
    }

    @Test("parses both github-favorites and github-favorite aliases")
    func parsesGithubFavorites() {
        #expect(DeepLinkParser.parse("swiftarch://github-favorites") == .githubFavorites)
        #expect(DeepLinkParser.parse("swiftarch://github-favorite") == .githubFavorites)
    }

    @Test("parses github-detail with URL decoding and trimming")
    func parsesGithubDetail() {
        #expect(
            DeepLinkParser.parse("swiftarch://github-detail/octocat")
                == .githubDetail(username: "octocat")
        )
        #expect(
            DeepLinkParser.parse("swiftarch://github-detail/%20octo%2Dcat%20")
                == .githubDetail(username: "octo-cat")
        )
        #expect(
            DeepLinkParser.parse("swiftarch://github-detail/torvalds/")
                == .githubDetail(username: "torvalds")
        )
    }

    @Test("rejects blank usernames, unknown hosts, wrong schemes, and extra path segments")
    func rejectsInvalidDeepLinks() {
        #expect(DeepLinkParser.parse("swiftarch://github-detail/") == nil)
        #expect(DeepLinkParser.parse("swiftarch://github-detail/%20%20") == nil)
        #expect(DeepLinkParser.parse("swiftarch://github-detail") == nil)
        #expect(DeepLinkParser.parse("swiftarch://github-detail/a/b") == nil)
        #expect(DeepLinkParser.parse("https://github.com/octocat") == nil)
        #expect(DeepLinkParser.parse("swiftarch://unknown-route") == nil)
        #expect(DeepLinkParser.parse("   ") == nil)
    }
}
