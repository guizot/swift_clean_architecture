import Foundation

public struct ToggleFavoriteUserUseCase: Sendable {
    private let repository: any GithubRepository
    private let now: @Sendable () -> Date

    public init(
        repository: any GithubRepository,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.repository = repository
        self.now = now
    }

    public func callAsFunction(
        detail: GithubUserDetail,
        currentlyFavorite: Bool
    ) async throws(GithubError) -> Bool {
        if currentlyFavorite {
            try await repository.deleteFavorite(id: detail.id)
            return false
        } else {
            try await repository.saveFavorite(detail.toFavorite(createdAt: now()))
            return true
        }
    }
}
