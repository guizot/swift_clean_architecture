import DesignSystem
import Domain
import Foundation
import Observation

@Observable
@MainActor
public final class GithubFavoriteViewModel {
    public private(set) var favorites: [FavoriteGithubUser] = []
    public private(set) var isLoading: Bool = true
    public private(set) var errorMessage: String?
    public private(set) var toast: ToastMessage?
    public private(set) var lastDeleted: FavoriteGithubUser?

    private let observeFavorites: ObserveFavoriteUsersUseCase
    private let getFavorites: GetFavoriteUsersUseCase
    private let deleteFavorite: DeleteFavoriteUserUseCase
    private let restoreFavorite: RestoreFavoriteUserUseCase

    private var observationTask: Task<Void, Never>?

    public init(
        observeFavorites: ObserveFavoriteUsersUseCase,
        getFavorites: GetFavoriteUsersUseCase,
        deleteFavorite: DeleteFavoriteUserUseCase,
        restoreFavorite: RestoreFavoriteUserUseCase
    ) {
        self.observeFavorites = observeFavorites
        self.getFavorites = getFavorites
        self.deleteFavorite = deleteFavorite
        self.restoreFavorite = restoreFavorite
    }

    public func startObserving() {
        observationTask?.cancel()
        if favorites.isEmpty {
            isLoading = true
        }
        errorMessage = nil

        let stream = observeFavorites()
        observationTask = Task { [weak self] in
            for await items in stream {
                guard let self, !Task.isCancelled else { break }
                self.favorites = items
                self.isLoading = false
                self.errorMessage = nil
            }
        }
    }

    public func stopObserving() {
        observationTask?.cancel()
        observationTask = nil
    }

    public func refresh() async {
        errorMessage = nil
        do {
            let loaded = try await getFavorites()
            favorites = loaded
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }

    public func delete(_ user: FavoriteGithubUser) async {
        do {
            try await deleteFavorite(id: user.id)
            lastDeleted = user
            favorites.removeAll { $0.id == user.id }
            toast = ToastMessage(
                message: "Removed \(user.login) from favorites",
                actionLabel: "Undo"
            )
        } catch {
            toast = ToastMessage(message: error.localizedDescription)
        }
    }

    public func undoDelete() async {
        guard let deleted = lastDeleted else { return }
        lastDeleted = nil
        toast = nil

        do {
            try await restoreFavorite(deleted)
            if !favorites.contains(where: { $0.id == deleted.id }) {
                favorites = (favorites + [deleted]).sorted { $0.createdAt > $1.createdAt }
            }
        } catch {
            lastDeleted = deleted
            toast = ToastMessage(message: error.localizedDescription)
        }
    }

    public func dismissToast() {
        toast = nil
    }

    public func shareText(for user: FavoriteGithubUser) -> String {
        GithubSearchPolicy.shareText(login: user.login, htmlUrl: user.htmlUrl)
    }
}
