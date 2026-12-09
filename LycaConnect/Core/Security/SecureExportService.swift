import CryptoKit
import Foundation
import Security

struct SecureExportService {
    static let keyAccount = "secureExportKey"

    enum ExportError: LocalizedError {
        case keyUnavailable
        case encryptionFailed
        case decryptionFailed

        var errorDescription: String? {
            switch self {
            case .keyUnavailable: return "The Keychain is unavailable, so an encrypted export cannot be created."
            case .encryptionFailed: return "The export could not be encrypted."
            case .decryptionFailed: return "The encrypted export could not be read with this device's key."
            }
        }
    }

    static func loadOrCreateKey() -> Data? {
        if let existing = KeychainHelper.shared.readSecret(account: keyAccount) {
            return existing
        }
        var key = Data(count: 32)
        let status = key.withUnsafeMutableBytes { buffer -> OSStatus in
            guard let base = buffer.baseAddress else { return errSecParam }
            return SecRandomCopyBytes(kSecRandomDefault, 32, base)
        }
        guard status == errSecSuccess else { return nil }
        guard KeychainHelper.shared.saveSecret(key, account: keyAccount) else { return nil }
        return key
    }

    static func deleteKey() {
        KeychainHelper.shared.deleteSecret(account: keyAccount)
    }

    static func encrypt(_ plaintext: Data, key: Data) throws -> Data {
        guard key.count == 32 else { throw ExportError.encryptionFailed }
        let symmetricKey = SymmetricKey(data: key)
        guard let sealed = try? AES.GCM.seal(plaintext, using: symmetricKey),
              let combined = sealed.combined else {
            throw ExportError.encryptionFailed
        }
        return combined
    }

    static func decrypt(_ ciphertext: Data, key: Data) throws -> Data {
        guard key.count == 32 else { throw ExportError.decryptionFailed }
        let symmetricKey = SymmetricKey(data: key)
        guard let box = try? AES.GCM.SealedBox(combined: ciphertext),
              let opened = try? AES.GCM.open(box, using: symmetricKey) else {
            throw ExportError.decryptionFailed
        }
        return opened
    }

    static func fileName(date: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd-HHmm"
        return "lyca-connect-export-\(formatter.string(from: date)).lycaenc"
    }

    static func writeEncryptedExport(plaintext: Data) throws -> URL {
        guard let key = loadOrCreateKey() else { throw ExportError.keyUnavailable }
        let encrypted = try encrypt(plaintext, key: key)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName())
        try encrypted.write(to: url, options: .atomic)
        return url
    }
}
