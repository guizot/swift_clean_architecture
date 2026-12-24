import Domain
import Foundation
import Security

public struct KeychainTokenStore: TokenProvider, Sendable {
    public let service: String
    public let account: String

    public init(
        service: String = "com.guizot.swiftcleanarchitecture.github",
        account: String = "github_pat"
    ) {
        self.service = service
        self.account = account
    }

    public func token() -> String? {
        var query = baseQuery()
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess,
            let data = result as? Data,
            let raw = String(data: data, encoding: .utf8)
        else {
            return nil
        }

        return TokenNormalizer.normalize(raw)
    }

    public func saveToken(_ token: String) throws(GithubError) {
        guard let normalized = TokenNormalizer.normalize(token) else {
            try deleteToken()
            return
        }

        guard let data = normalized.data(using: .utf8) else {
            throw .storage("Failed to encode token as UTF-8")
        }

        var addQuery = baseQuery()
        addQuery[kSecValueData as String] = data
        addQuery[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly

        let addStatus = SecItemAdd(addQuery as CFDictionary, nil)
        if addStatus == errSecSuccess {
            return
        }

        if addStatus == errSecDuplicateItem {
            let attributesToUpdate: [String: Any] = [
                kSecValueData as String: data,
                kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
            ]
            let updateStatus = SecItemUpdate(
                baseQuery() as CFDictionary,
                attributesToUpdate as CFDictionary
            )
            guard updateStatus == errSecSuccess else {
                throw .storage("Keychain update failed (OSStatus \(updateStatus))")
            }
            return
        }

        throw .storage("Keychain save failed (OSStatus \(addStatus))")
    }

    public func deleteToken() throws(GithubError) {
        let status = SecItemDelete(baseQuery() as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw .storage("Keychain delete failed (OSStatus \(status))")
        }
    }

    private func baseQuery() -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
    }
}
