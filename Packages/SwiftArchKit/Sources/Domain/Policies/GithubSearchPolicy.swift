import Foundation

public enum GithubSearchPolicy: Sendable {
    public static let defaultQuery = "followers:>10000"
    public static let defaultPageSize = 10
    public static let maxSearchResults = 1000

    public static func normalizeQuery(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? defaultQuery : trimmed
    }

    public static func nextPage(
        currentPage: Int,
        lastPageCount: Int,
        loadedCount: Int,
        totalCount: Int,
        pageSize: Int = defaultPageSize
    ) -> Int? {
        guard pageSize > 0, lastPageCount >= pageSize else {
            return nil
        }

        let effectiveTotal = min(max(totalCount, 0), maxSearchResults)
        guard loadedCount < effectiveTotal else {
            return nil
        }

        return currentPage + 1
    }

    public static func shareText(login: String, htmlUrl: String) -> String {
        "GITHUB: \(login) - URL: \(htmlUrl)"
    }

    public static func normalizeExternalURL(_ raw: String) -> URL? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return nil
        }

        let candidate: String
        if trimmed.hasPrefix("//") {
            candidate = "https:\(trimmed)"
        } else if hasValidSchemePrefix(trimmed) {
            candidate = trimmed
        } else {
            candidate = "https://\(trimmed)"
        }

        guard
            let url = URL(string: candidate, encodingInvalidCharacters: false),
            let scheme = url.scheme,
            !scheme.isEmpty,
            let host = url.host,
            !host.isEmpty
        else {
            return nil
        }

        return url
    }

    private static func hasValidSchemePrefix(_ value: String) -> Bool {
        guard let separatorRange = value.range(of: "://") else {
            return false
        }
        let scheme = value[..<separatorRange.lowerBound]
        guard let first = scheme.first, first.isASCII, first.isLetter else {
            return false
        }
        return scheme.allSatisfy { char in
            char.isASCII && (char.isLetter || char.isNumber || char == "+" || char == "-" || char == ".")
        }
    }
}
