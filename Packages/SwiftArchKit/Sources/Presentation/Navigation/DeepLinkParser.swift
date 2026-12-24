import Foundation

public enum DeepLinkParser: Sendable {
    public static let supportedSchemes: Set<String> = ["swiftarch"]

    public static func parse(_ urlString: String) -> AppRoute? {
        let trimmed = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let url = URL(string: trimmed) else {
            return nil
        }
        return parse(url)
    }

    public static func parse(_ url: URL) -> AppRoute? {
        guard
            let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
            let scheme = components.scheme?.lowercased(),
            supportedSchemes.contains(scheme),
            let host = components.host?.lowercased(),
            !host.isEmpty
        else {
            return nil
        }

        let rawSegments = components.percentEncodedPath
            .split(separator: "/", omittingEmptySubsequences: true)
            .map(String.init)

        switch host {
        case "github-list":
            guard rawSegments.isEmpty else { return nil }
            return .githubList

        case "github-favorites", "github-favorite":
            guard rawSegments.isEmpty else { return nil }
            return .githubFavorites

        case "settings":
            guard rawSegments.isEmpty else { return nil }
            return .settings

        case "github-detail":
            guard rawSegments.count == 1 else { return nil }
            let decoded = rawSegments[0].removingPercentEncoding ?? rawSegments[0]
            let username = decoded.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !username.isEmpty else { return nil }
            return .githubDetail(username: username)

        default:
            return nil
        }
    }
}
