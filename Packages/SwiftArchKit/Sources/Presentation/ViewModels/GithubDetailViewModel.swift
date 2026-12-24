import DesignSystem
import Domain
import Foundation
import Observation

public struct ProfileInfoRow: Identifiable, Equatable, Sendable {
    public let id: String
    public let label: String
    public let value: String
    public let url: URL?

    public init(
        id: String,
        label: String,
        value: String,
        url: URL? = nil
    ) {
        self.id = id
        self.label = label
        self.value = value
        self.url = url
    }
}

@Observable
@MainActor
public final class GithubDetailViewModel {
    public let username: String
    public private(set) var detail: GithubUserDetail?
    public private(set) var isLoading: Bool = false
    public private(set) var errorMessage: String?
    public private(set) var isFavorite: Bool = false
    public private(set) var toast: ToastMessage?

    private let getUserDetail: GetGithubUserDetailUseCase
    private let observeIsFavorite: ObserveIsFavoriteUserUseCase
    private let toggleFavoriteUseCase: ToggleFavoriteUserUseCase

    private var favoriteObservationTask: Task<Void, Never>?
    private var observedLogin: String?

    public init(
        username: String,
        getUserDetail: GetGithubUserDetailUseCase,
        observeIsFavorite: ObserveIsFavoriteUserUseCase,
        toggleFavorite: ToggleFavoriteUserUseCase
    ) {
        self.username = username
        self.getUserDetail = getUserDetail
        self.observeIsFavorite = observeIsFavorite
        self.toggleFavoriteUseCase = toggleFavorite
    }

    public var displayTitle: String {
        if let detail {
            return detail.displayName
        }
        let trimmed = username.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "GitHub Detail" : trimmed
    }

    public var browserURL: URL? {
        guard let detail else { return nil }
        return GithubSearchPolicy.normalizeExternalURL(detail.htmlUrl)
    }

    public var shareText: String? {
        guard let detail else { return nil }
        return GithubSearchPolicy.shareText(login: detail.login, htmlUrl: detail.htmlUrl)
    }

    public var profileInfoRows: [ProfileInfoRow] {
        guard let detail else { return [] }

        var rows: [ProfileInfoRow] = []

        if let company = trimmedNonEmpty(detail.company) {
            rows.append(ProfileInfoRow(id: "company", label: "Company", value: company))
        }

        if let location = trimmedNonEmpty(detail.location) {
            rows.append(ProfileInfoRow(id: "location", label: "Location", value: location))
        }

        if let website = trimmedNonEmpty(detail.blog) {
            rows.append(
                ProfileInfoRow(
                    id: "website",
                    label: "Website",
                    value: website,
                    url: GithubSearchPolicy.normalizeExternalURL(website)
                )
            )
        }

        if let email = trimmedNonEmpty(detail.email) {
            rows.append(ProfileInfoRow(id: "email", label: "Email", value: email))
        }

        if let rawTwitter = trimmedNonEmpty(detail.twitterUsername) {
            let handle =
                rawTwitter.hasPrefix("@")
                ? String(rawTwitter.dropFirst()).trimmingCharacters(in: .whitespacesAndNewlines)
                : rawTwitter
            if !handle.isEmpty {
                rows.append(
                    ProfileInfoRow(
                        id: "twitter",
                        label: "Twitter / X",
                        value: "@\(handle)"
                    )
                )
            }
        }

        if let accountType = trimmedNonEmpty(detail.type) {
            rows.append(
                ProfileInfoRow(
                    id: "accountType",
                    label: "Account Type",
                    value: accountType
                )
            )
        }

        if let createdAt = trimmedNonEmpty(detail.createdAt) {
            let joinedDate = String(createdAt.prefix(10))
            if !joinedDate.isEmpty {
                rows.append(
                    ProfileInfoRow(
                        id: "joined",
                        label: "Joined",
                        value: joinedDate
                    )
                )
            }
        }

        return rows
    }

    public func load() async {
        isLoading = true
        errorMessage = nil

        do {
            let loaded = try await getUserDetail(username: username)
            detail = loaded
            isLoading = false
            if observedLogin?.lowercased() != loaded.login.lowercased() {
                startObservingFavorite(login: loaded.login)
            }
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }

    public func startObservingFavorite() {
        let targetLogin = detail?.login ?? username
        startObservingFavorite(login: targetLogin)
    }

    public func stopObservingFavorite() {
        favoriteObservationTask?.cancel()
        favoriteObservationTask = nil
    }

    public func toggleFavorite() async {
        guard let detail else { return }

        do {
            let nowFavorite = try await toggleFavoriteUseCase(
                detail: detail,
                currentlyFavorite: isFavorite
            )
            isFavorite = nowFavorite
            let message =
                nowFavorite
                ? "Added \(detail.login) to favorites"
                : "Removed \(detail.login) from favorites"
            toast = ToastMessage(message: message)
        } catch {
            toast = ToastMessage(message: error.localizedDescription)
        }
    }

    public func dismissToast() {
        toast = nil
    }

    // MARK: - Private Helpers

    private func startObservingFavorite(login: String) {
        favoriteObservationTask?.cancel()
        observedLogin = login
        let stream = observeIsFavorite(login: login)

        favoriteObservationTask = Task { [weak self] in
            for await status in stream {
                guard let self, !Task.isCancelled else { break }
                self.isFavorite = status
            }
        }
    }

    private func trimmedNonEmpty(_ value: String?) -> String? {
        guard let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else {
            return nil
        }
        return trimmed
    }
}
