import Domain
import Foundation
import Presentation
import Testing

@Suite("GithubFavoriteViewModel")
@MainActor
struct GithubFavoriteViewModelTests {
    private func makeFavorite(id: Int, login: String, offset: TimeInterval) -> FavoriteGithubUser {
        FavoriteGithubUser(
            id: id,
            login: login,
            avatarUrl: "https://avatars.githubusercontent.com/u/\(id)",
            htmlUrl: "https://github.com/\(login)",
            createdAt: Date(timeIntervalSince1970: 1_700_000_000 + offset)
        )
    }

    @Test("streams favorites reactively and supports delete + Undo restore flow")
    func observesDeletesAndRestoresFavorite() async {
        let first = makeFavorite(id: 1, login: "torvalds", offset: 100)
        let second = makeFavorite(id: 2, login: "octocat", offset: 200)
        let repo = MockGithubRepository(initialFavorites: [first, second])

        let vm = GithubFavoriteViewModel(
            observeFavorites: ObserveFavoriteUsersUseCase(repository: repo),
            getFavorites: GetFavoriteUsersUseCase(repository: repo),
            deleteFavorite: DeleteFavoriteUserUseCase(repository: repo),
            restoreFavorite: RestoreFavoriteUserUseCase(repository: repo)
        )

        #expect(vm.isLoading == true)
        vm.startObserving()

        let loaded = await waitUntil { !vm.isLoading && vm.favorites == [second, first] }
        #expect(loaded)
        #expect(vm.shareText(for: second) == "GITHUB: octocat - URL: https://github.com/octocat")

        // Delete item -> updates list, records lastDeleted, shows Undo toast
        await vm.delete(second)
        #expect(vm.favorites == [first])
        #expect(vm.lastDeleted == second)
        #expect(vm.toast?.message == "Removed octocat from favorites")
        #expect(vm.toast?.actionLabel == "Undo")
        #expect(repo.favoritesSnapshot == [first])

        // Undo restore -> re-inserts favorite and clears toast/lastDeleted
        await vm.undoDelete()
        #expect(vm.lastDeleted == nil)
        #expect(vm.toast == nil)
        #expect(vm.favorites == [second, first])
        #expect(repo.favoritesSnapshot == [second, first])

        vm.stopObserving()
    }

    @Test("refresh surfaces storage errors when favorites cannot be loaded")
    func refreshHandlesError() async {
        let repo = MockGithubRepository()
        repo.setGetFavoritesError(.storage("Database unavailable"))

        let vm = GithubFavoriteViewModel(
            observeFavorites: ObserveFavoriteUsersUseCase(repository: repo),
            getFavorites: GetFavoriteUsersUseCase(repository: repo),
            deleteFavorite: DeleteFavoriteUserUseCase(repository: repo),
            restoreFavorite: RestoreFavoriteUserUseCase(repository: repo)
        )

        await vm.refresh()

        #expect(vm.isLoading == false)
        #expect(vm.errorMessage == "Database unavailable")
        #expect(vm.favorites.isEmpty)
    }
}
