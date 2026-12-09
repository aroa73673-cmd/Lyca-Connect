import Foundation

/// SIM profile: manually entered plan details. The app does NOT log into any
/// Lyca account and does not read plan details from the carrier — the user
/// enters them. Phone number lives in the Keychain, not here.
struct SIMProfile: Codable, Sendable {
    var planName: String
    var contractStartDate: Date?
    var renewalDate: Date?
    var notes: String

    static let `default` = SIMProfile(
        planName: "Lyca Mobile — 24 Month Plan",
        contractStartDate: nil,
        renewalDate: nil,
        notes: ""
    )
}

@MainActor
final class ProfileStore: ObservableObject {
    static let shared = ProfileStore()
    @Published private(set) var profile: SIMProfile = .default

    private let fileName = "sim-profile.json"

    private var fileURL: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent(fileName)
    }

    init() { load() }

    func load() {
        guard let url = fileURL, let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode(SIMProfile.self, from: data) else {
            profile = .default
            return
        }
        profile = decoded
    }

    func save(_ profile: SIMProfile) {
        self.profile = profile
        guard let url = fileURL else { return }
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                                 withIntermediateDirectories: true)
        if let data = try? JSONEncoder().encode(profile) {
            try? data.write(to: url, options: .atomic)
        }
    }

    func deleteProfile() {
        profile = .default
        if let url = fileURL { try? FileManager.default.removeItem(at: url) }
        KeychainHelper.shared.deletePhoneNumber()
    }
}
