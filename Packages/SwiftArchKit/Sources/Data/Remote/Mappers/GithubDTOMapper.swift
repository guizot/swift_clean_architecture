import Domain
import Foundation

public enum GithubDTOMapper: Sendable {
    public static func mapUser(_ dto: GithubUserDTO) -> GithubUser {
        GithubUser(
            id: dto.id,
            login: dto.login,
            avatarUrl: trimmedNonEmpty(dto.avatarUrl) ?? "",
            htmlUrl: trimmedNonEmpty(dto.htmlUrl) ?? trimmedNonEmpty(dto.url) ?? "",
            type: trimmedNonEmpty(dto.type) ?? "User"
        )
    }

    public static func mapUserDetail(_ dto: GithubUserDetailDTO) -> GithubUserDetail {
        GithubUserDetail(
            id: dto.id,
            login: dto.login,
            name: trimmedNonEmpty(dto.name),
            avatarUrl: trimmedNonEmpty(dto.avatarUrl) ?? "",
            htmlUrl: trimmedNonEmpty(dto.htmlUrl) ?? trimmedNonEmpty(dto.url) ?? "",
            bio: trimmedNonEmpty(dto.bio),
            company: trimmedNonEmpty(dto.company),
            location: trimmedNonEmpty(dto.location),
            blog: trimmedNonEmpty(dto.blog),
            email: trimmedNonEmpty(dto.email),
            twitterUsername: trimmedNonEmpty(dto.twitterUsername),
            type: trimmedNonEmpty(dto.type) ?? "User",
            publicRepos: dto.publicRepos ?? 0,
            publicGists: dto.publicGists ?? 0,
            followers: dto.followers ?? 0,
            following: dto.following ?? 0,
            createdAt: trimmedNonEmpty(dto.createdAt)
        )
    }

    private static func trimmedNonEmpty(_ value: String?) -> String? {
        guard let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines),
            !trimmed.isEmpty
        else {
            return nil
        }
        return trimmed
    }
}
