import Foundation

public protocol TokenProvider: Sendable {
    func token() -> String?
}

public struct StaticTokenProvider: TokenProvider, Sendable {
    private let value: String?

    public init(_ token: String? = nil) {
        self.value = token
    }

    public func token() -> String? {
        value
    }
}

public struct EnvironmentTokenProvider: TokenProvider, Sendable {
    private let key: String
    private let environment: [String: String]?

    public init(key: String = "GITHUB_TOKEN", environment: [String: String]? = nil) {
        self.key = key
        self.environment = environment
    }

    public func token() -> String? {
        let source = environment ?? ProcessInfo.processInfo.environment
        return TokenNormalizer.normalize(source[key])
    }
}

public struct BundleTokenProvider: TokenProvider, Sendable {
    private let resolvedValue: String?

    public init(bundle: Bundle = .main, key: String = "GITHUB_TOKEN") {
        let raw = bundle.object(forInfoDictionaryKey: key) as? String
        self.resolvedValue = TokenNormalizer.normalize(raw)
    }

    public func token() -> String? {
        resolvedValue
    }
}

public struct CompositeTokenProvider: TokenProvider, Sendable {
    private let providers: [any TokenProvider]

    public init(providers: [any TokenProvider]) {
        self.providers = providers
    }

    public static func standard(
        bundle: Bundle = .main,
        key: String = "GITHUB_TOKEN",
        keychainStore: KeychainTokenStore = KeychainTokenStore()
    ) -> CompositeTokenProvider {
        CompositeTokenProvider(providers: [
            EnvironmentTokenProvider(key: key),
            BundleTokenProvider(bundle: bundle, key: key),
            keychainStore,
        ])
    }

    public func token() -> String? {
        for provider in providers {
            if let normalized = TokenNormalizer.normalize(provider.token()) {
                return normalized
            }
        }
        return nil
    }
}

enum TokenNormalizer {
    static func normalize(_ raw: String?) -> String? {
        guard let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines),
            !trimmed.isEmpty
        else {
            return nil
        }

        // Ignore unresolved Xcode Info.plist build setting placeholders like "$(GITHUB_TOKEN)".
        if trimmed.hasPrefix("$(") && trimmed.hasSuffix(")") {
            return nil
        }

        return trimmed
    }
}
