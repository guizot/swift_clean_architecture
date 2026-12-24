import Foundation

public struct ObserveIsFavoriteUserUseCase: Sendable {
    private let repository: any GithubRepository

    public init(repository: any GithubRepository) {
        self.repository = repository
    }

    public func callAsFunction(login: String) -> AsyncStream<Bool> {
        let trimmed = login.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return AsyncStream { continuation in
                continuation.yield(false)
                continuation.finish()
            }
        }
        return repository.observeIsFavorite(login: trimmed)
    }
}
