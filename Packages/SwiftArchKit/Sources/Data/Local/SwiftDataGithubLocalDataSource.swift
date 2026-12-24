import Domain
import Foundation
import SwiftData

@ModelActor
public actor SwiftDataGithubLocalDataSource: GithubLocalDataSource {
    private struct IsFavoriteObserver {
        let loginLowercased: String
        var lastValue: Bool
        let continuation: AsyncStream<Bool>.Continuation
    }

    private var favoritesContinuations: [UUID: AsyncStream<[FavoriteGithubUser]>.Continuation] = [:]
    private var isFavoriteObservers: [UUID: IsFavoriteObserver] = [:]

    public static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema([FavoriteGithubUserRecord.self])
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: inMemory
        )
        return try ModelContainer(for: schema, configurations: [configuration])
    }

    nonisolated public func observeFavorites() -> AsyncStream<[FavoriteGithubUser]> {
        AsyncStream { continuation in
            let id = UUID()
            let registerTask = Task { [weak self] in
                guard let self else {
                    continuation.finish()
                    return
                }
                await self.registerFavoritesContinuation(id: id, continuation: continuation)
            }
            continuation.onTermination = { [weak self] _ in
                registerTask.cancel()
                guard let self else { return }
                Task {
                    await self.removeFavoritesContinuation(id: id)
                }
            }
        }
    }

    public func getFavorites() async throws(GithubError) -> [FavoriteGithubUser] {
        do {
            return try fetchFavorites()
        } catch {
            throw .storage("Failed to fetch favorite users: \(error.localizedDescription)")
        }
    }

    nonisolated public func observeIsFavorite(login: String) -> AsyncStream<Bool> {
        let normalizedLogin = login.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !normalizedLogin.isEmpty else {
            return AsyncStream { continuation in
                continuation.yield(false)
                continuation.finish()
            }
        }

        return AsyncStream { continuation in
            let id = UUID()
            let registerTask = Task { [weak self] in
                guard let self else {
                    continuation.finish()
                    return
                }
                await self.registerIsFavoriteContinuation(
                    id: id,
                    loginLowercased: normalizedLogin,
                    continuation: continuation
                )
            }
            continuation.onTermination = { [weak self] _ in
                registerTask.cancel()
                guard let self else { return }
                Task {
                    await self.removeIsFavoriteContinuation(id: id)
                }
            }
        }
    }

    public func saveFavorite(_ user: FavoriteGithubUser) async throws(GithubError) {
        do {
            let targetID = user.id
            var descriptor = FetchDescriptor<FavoriteGithubUserRecord>(
                predicate: #Predicate { record in
                    record.id == targetID
                }
            )
            descriptor.fetchLimit = 1

            if let existing = try modelContext.fetch(descriptor).first {
                existing.update(from: user)
            } else {
                modelContext.insert(FavoriteGithubUserRecord(user: user))
            }

            try modelContext.save()
            broadcastCurrentState()
        } catch {
            throw .storage("Failed to save favorite user: \(error.localizedDescription)")
        }
    }

    public func deleteFavorite(id: Int) async throws(GithubError) {
        do {
            let targetID = id
            let descriptor = FetchDescriptor<FavoriteGithubUserRecord>(
                predicate: #Predicate { record in
                    record.id == targetID
                }
            )
            let matches = try modelContext.fetch(descriptor)
            for record in matches {
                modelContext.delete(record)
            }
            try modelContext.save()
            broadcastCurrentState()
        } catch {
            throw .storage("Failed to delete favorite user: \(error.localizedDescription)")
        }
    }

    private func fetchFavorites() throws -> [FavoriteGithubUser] {
        let descriptor = FetchDescriptor<FavoriteGithubUserRecord>(
            sortBy: [SortDescriptor(\FavoriteGithubUserRecord.createdAt, order: .reverse)]
        )
        return try modelContext.fetch(descriptor).map { $0.toDomain() }
    }

    private func fetchIsFavorite(loginLowercased: String) throws -> Bool {
        var descriptor = FetchDescriptor<FavoriteGithubUserRecord>(
            predicate: #Predicate { record in
                record.loginLowercased == loginLowercased
            }
        )
        descriptor.fetchLimit = 1
        return try !modelContext.fetch(descriptor).isEmpty
    }

    private func registerFavoritesContinuation(
        id: UUID,
        continuation: AsyncStream<[FavoriteGithubUser]>.Continuation
    ) {
        guard !Task.isCancelled else {
            continuation.finish()
            return
        }
        favoritesContinuations[id] = continuation
        let snapshot = (try? fetchFavorites()) ?? []
        continuation.yield(snapshot)
    }

    private func removeFavoritesContinuation(id: UUID) {
        favoritesContinuations.removeValue(forKey: id)
    }

    private func registerIsFavoriteContinuation(
        id: UUID,
        loginLowercased: String,
        continuation: AsyncStream<Bool>.Continuation
    ) {
        guard !Task.isCancelled else {
            continuation.finish()
            return
        }
        let current = (try? fetchIsFavorite(loginLowercased: loginLowercased)) ?? false
        isFavoriteObservers[id] = IsFavoriteObserver(
            loginLowercased: loginLowercased,
            lastValue: current,
            continuation: continuation
        )
        continuation.yield(current)
    }

    private func removeIsFavoriteContinuation(id: UUID) {
        isFavoriteObservers.removeValue(forKey: id)
    }

    private func broadcastCurrentState() {
        let snapshot = (try? fetchFavorites()) ?? []
        for continuation in favoritesContinuations.values {
            continuation.yield(snapshot)
        }

        guard !isFavoriteObservers.isEmpty else { return }

        let favoriteLogins = Set(snapshot.map { $0.login.lowercased() })
        for (id, var observer) in isFavoriteObservers {
            let isFavorite = favoriteLogins.contains(observer.loginLowercased)
            if isFavorite != observer.lastValue {
                observer.lastValue = isFavorite
                isFavoriteObservers[id] = observer
                observer.continuation.yield(isFavorite)
            }
        }
    }
}
