import Foundation
import Security

/// Minimal Keychain wrapper for the optional phone number.
/// Only the phone number is stored in the Keychain — never in UserDefaults.
/// Sendable: the type holds only immutable configuration and all methods are
/// stateless wrappers around the thread-safe Keychain (SecItem) APIs.
final class KeychainHelper: Sendable {
    static let shared = KeychainHelper()
    private init() {}

    private let service = "com.private.lycaconnect"
    private let phoneAccount = "simPhoneNumber"

    @discardableResult
    func savePhoneNumber(_ number: String) -> Bool {
        guard !number.isEmpty else { return deletePhoneNumber() }
        let data = Data(number.utf8)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: phoneAccount
        ]
        SecItemDelete(query as CFDictionary)
        var attributes = query
        attributes[kSecValueData as String] = data
        attributes[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        return SecItemAdd(attributes as CFDictionary, nil) == errSecSuccess
    }

    func readPhoneNumber() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: phoneAccount,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    @discardableResult
    func deletePhoneNumber() -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: phoneAccount
        ]
        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound
    }

    /// True when a phone number is currently stored.
    var hasPhoneNumber: Bool { readPhoneNumber() != nil }

    /// Probes whether the Keychain is usable in this environment by writing
    /// and deleting a throwaway item. Returns the OSStatus of the write.
    /// `errSecSuccess` (or `errSecDuplicateItem`, which also proves the
    /// Keychain answers) means usable. Other statuses — e.g.
    /// `errSecMissingEntitlement` (-34018) for an unsigned build, or
    /// `errSecNotAvailable` (-25291) on a simulator whose security daemon
    /// is not ready — mean the environment cannot provide a Keychain at
    /// all, which is an environment limit, not an app bug.
    func probeAvailability() -> OSStatus {
        let probeAccount = "__lyca_probe__"
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: probeAccount
        ]
        var attributes = query
        attributes[kSecValueData as String] = Data("probe".utf8)
        attributes[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        let status = SecItemAdd(attributes as CFDictionary, nil)
        SecItemDelete(query as CFDictionary)
        return status
    }

    @discardableResult
    func saveSecret(_ data: Data, account: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
        var attributes = query
        attributes[kSecValueData as String] = data
        attributes[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        return SecItemAdd(attributes as CFDictionary, nil) == errSecSuccess
    }

    func readSecret(account: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data else { return nil }
        return data
    }

    func deleteSecret(account: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
    }

    /// Deletes every Keychain item for this service.
    func deleteAll() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service
        ]
        SecItemDelete(query as CFDictionary)
    }
}
