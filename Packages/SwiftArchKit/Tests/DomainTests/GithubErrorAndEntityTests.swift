import Domain
import Foundation
import Testing

@Suite("GithubError")
struct GithubErrorTests {
    @Test("errorDescription matches contract for all cases")
    func errorDescriptions() {
        #expect(GithubError.missingUsername.errorDescription == "Username is missing")
        #expect(
            GithubError.httpStatus(403, context: "GitHub search failed").errorDescription
                == "GitHub search failed (HTTP 403)"
        )
        #expect(
            GithubError.httpStatus(404, context: "Failed to load user 'octocat'").errorDescription
                == "Failed to load user 'octocat' (HTTP 404)"
        )
        #expect(
            GithubError.network("The Internet connection appears to be offline.").errorDescription
                == "The Internet connection appears to be offline.")
        #expect(GithubError.decoding("Invalid JSON payload").errorDescription == "Invalid JSON payload")
        #expect(GithubError.storage("Failed to save favorite").errorDescription == "Failed to save favorite")
    }

    @Test("Equatable compares associated values accurately")
    func errorEquality() {
        #expect(GithubError.missingUsername == .missingUsername)
        #expect(GithubError.httpStatus(404, context: "Not found") == .httpStatus(404, context: "Not found"))
        #expect(GithubError.httpStatus(404, context: "A") != .httpStatus(404, context: "B"))
        #expect(GithubError.httpStatus(404, context: "A") != .httpStatus(500, context: "A"))
        #expect(GithubError.network("err") != .storage("err"))
    }
}

@Suite("Domain Entities")
struct DomainEntitiesTests {
    @Test("GithubUser defaults type to User")
    func githubUserDefaults() {
        let user = GithubUser(
            id: 1,
            login: "octocat",
            avatarUrl: "https://avatars.githubusercontent.com/u/1",
            htmlUrl: "https://github.com/octocat"
        )
        #expect(user.type == "User")
        #expect(user.id == 1)
    }

    @Test("GithubUserDetail displayName prefers name and falls back to login")
    func detailDisplayName() {
        let named = GithubUserDetail(
            id: 1,
            login: "octocat",
            name: "The Octocat",
            avatarUrl: "https://avatars.githubusercontent.com/u/1",
            htmlUrl: "https://github.com/octocat"
        )
        #expect(named.displayName == "The Octocat")

        let unnamed = GithubUserDetail(
            id: 2,
            login: "torvalds",
            name: nil,
            avatarUrl: "https://avatars.githubusercontent.com/u/2",
            htmlUrl: "https://github.com/torvalds"
        )
        #expect(unnamed.displayName == "torvalds")
    }

    @Test("GithubUserDetail toFavorite maps fields and timestamp")
    func detailToFavorite() {
        let fixedDate = Date(timeIntervalSince1970: 1_700_000_000)
        let detail = GithubUserDetail(
            id: 42,
            login: "octocat",
            name: "The Octocat",
            avatarUrl: "https://avatars.githubusercontent.com/u/42",
            htmlUrl: "https://github.com/octocat",
            bio: "Mascot"
        )

        let favorite = detail.toFavorite(createdAt: fixedDate)
        #expect(
            favorite
                == FavoriteGithubUser(
                    id: 42,
                    login: "octocat",
                    avatarUrl: "https://avatars.githubusercontent.com/u/42",
                    htmlUrl: "https://github.com/octocat",
                    createdAt: fixedDate
                ))
    }

    @Test("AppSettings defaults and enum display names match design spec")
    func appSettingsAndEnums() throws {
        let defaults = AppSettings()
        #expect(defaults.themeMode == .system)
        #expect(defaults.accent == .zinc)
        #expect(defaults.font == .system)

        #expect(AppThemeMode.allCases.map(\.displayName) == ["System", "Light", "Dark"])
        #expect(AppAccent.allCases.map(\.displayName) == ["Zinc", "Blue", "Green", "Purple", "Amber", "Red"])
        #expect(AppFont.allCases.map(\.displayName) == ["Default", "Rounded", "Serif", "Monospace"])

        let custom = AppSettings(themeMode: .dark, accent: .purple, font: .monospace)
        let data = try JSONEncoder().encode(custom)
        let decoded = try JSONDecoder().decode(AppSettings.self, from: data)
        #expect(decoded == custom)
    }
}
