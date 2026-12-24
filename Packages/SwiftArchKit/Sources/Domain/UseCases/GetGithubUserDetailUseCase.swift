import Foundation

public struct GetGithubUserDetailUseCase: Sendable {
    private let repository: any GithubRepository

    public init(repository: any GithubRepository) {
        self.repository = repository
    }

    public func callAsFunction(username: String) async throws(GithubError) -> GithubUserDetail {
        let trimmed = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw .missingUsername
        }
        return try await repository.getUserDetail(username: trimmed)
    }
}
