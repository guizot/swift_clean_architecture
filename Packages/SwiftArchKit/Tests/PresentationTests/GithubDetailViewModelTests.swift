import Domain
import Foundation
import Presentation
import Testing

@Suite("GithubDetailViewModel")
@MainActor
struct GithubDetailViewModelTests {
    private func makeDetail() -> GithubUserDetail {
        GithubUserDetail(
            id: 583_231,
            login: "octocat",
            name: "The Octocat",
            avatarUrl: "https://avatars.githubusercontent.com/u/583231",
            htmlUrl: "github.com/octocat",
            bio: "GitHub mascot",
            company: "  @github  ",
            location: " San Francisco ",
            blog: "  github.blog/octocat  ",
            email: " octocat@github.com ",
            twitterUsername: "  monatheoctocat ",
            type: " User ",
            publicRepos: 8,
            publicGists: 8,
            followers: 15_000,
            following: 9,
            createdAt: "2011-01-25T18:44:36Z"
        )
    }

    @Test("loads user detail, formats all 7 profile info rows, and normalizes URLs")
    func loadsDetailAndFormatsProfileRows() async {
        let repo = MockGithubRepository()
        let detail = makeDetail()
        repo.setDetailHandler { _ in detail }

        let vm = GithubDetailViewModel(
            username: "octocat",
            getUserDetail: GetGithubUserDetailUseCase(repository: repo),
            observeIsFavorite: ObserveIsFavoriteUserUseCase(repository: repo),
            toggleFavorite: ToggleFavoriteUserUseCase(repository: repo)
        )

        await vm.load()

        #expect(vm.isLoading == false)
        #expect(vm.errorMessage == nil)
        #expect(vm.detail == detail)
        #expect(vm.browserURL == URL(string: "https://github.com/octocat"))
        #expect(vm.shareText == "GITHUB: octocat - URL: github.com/octocat")

        let expectedRows: [ProfileInfoRow] = [
            ProfileInfoRow(id: "company", label: "Company", value: "@github", url: nil),
            ProfileInfoRow(id: "location", label: "Location", value: "San Francisco", url: nil),
            ProfileInfoRow(
                id: "website",
                label: "Website",
                value: "github.blog/octocat",
                url: URL(string: "https://github.blog/octocat")
            ),
            ProfileInfoRow(id: "email", label: "Email", value: "octocat@github.com", url: nil),
            ProfileInfoRow(id: "twitter", label: "Twitter / X", value: "@monatheoctocat", url: nil),
            ProfileInfoRow(id: "accountType", label: "Account Type", value: "User", url: nil),
            ProfileInfoRow(id: "joined", label: "Joined", value: "2011-01-25", url: nil),
        ]

        #expect(vm.profileInfoRows == expectedRows)
        vm.stopObservingFavorite()
    }

    @Test("omits empty and whitespace-only optional profile fields")
    func omitsBlankProfileFields() async {
        let repo = MockGithubRepository()
        let minimalDetail = GithubUserDetail(
            id: 1,
            login: "minimal",
            avatarUrl: "",
            htmlUrl: "https://github.com/minimal",
            company: "   ",
            location: nil,
            blog: "",
            email: "  \n ",
            twitterUsername: "@ ",
            type: "Organization",
            createdAt: "  "
        )
        repo.setDetailHandler { _ in minimalDetail }

        let vm = GithubDetailViewModel(
            username: "minimal",
            getUserDetail: GetGithubUserDetailUseCase(repository: repo),
            observeIsFavorite: ObserveIsFavoriteUserUseCase(repository: repo),
            toggleFavorite: ToggleFavoriteUserUseCase(repository: repo)
        )

        await vm.load()

        #expect(
            vm.profileInfoRows == [
                ProfileInfoRow(id: "accountType", label: "Account Type", value: "Organization", url: nil)
            ]
        )
        vm.stopObservingFavorite()
    }

    @Test("sets Username is missing error for blank username")
    func blankUsernameReturnsValidationError() async {
        let repo = MockGithubRepository()
        let vm = GithubDetailViewModel(
            username: "   ",
            getUserDetail: GetGithubUserDetailUseCase(repository: repo),
            observeIsFavorite: ObserveIsFavoriteUserUseCase(repository: repo),
            toggleFavorite: ToggleFavoriteUserUseCase(repository: repo)
        )

        await vm.load()

        #expect(vm.detail == nil)
        #expect(vm.errorMessage == "Username is missing")
        #expect(repo.detailCalls.isEmpty)
    }

    @Test("reactively observes favorite status and toggles with feedback toast")
    func observesFavoriteAndTogglesWithToast() async {
        let repo = MockGithubRepository()
        let detail = makeDetail()
        repo.setDetailHandler { _ in detail }

        let vm = GithubDetailViewModel(
            username: "octocat",
            getUserDetail: GetGithubUserDetailUseCase(repository: repo),
            observeIsFavorite: ObserveIsFavoriteUserUseCase(repository: repo),
            toggleFavorite: ToggleFavoriteUserUseCase(repository: repo)
        )

        vm.startObservingFavorite()
        await vm.load()

        #expect(vm.isFavorite == false)

        // Add to favorites
        await vm.toggleFavorite()
        #expect(vm.isFavorite == true)
        #expect(vm.toast?.message == "Added octocat to favorites")
        #expect(repo.favoritesSnapshot.count == 1)

        vm.dismissToast()
        #expect(vm.toast == nil)

        // Remove from favorites
        await vm.toggleFavorite()
        #expect(vm.isFavorite == false)
        #expect(vm.toast?.message == "Removed octocat from favorites")
        #expect(repo.favoritesSnapshot.isEmpty)

        // External favorite update propagates reactively
        repo.pushFavorites([detail.toFavorite()])
        let observed = await waitUntil { vm.isFavorite == true }
        #expect(observed)

        vm.stopObservingFavorite()
    }
}
