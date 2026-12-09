import Foundation
import SwiftUI

/// Shared app state: onboarding, haptics, notifications, retention.
/// All values are local-only; nothing leaves the device.
@MainActor
final class AppState: ObservableObject {
    @Published var hapticsEnabled: Bool {
        didSet { UserDefaults.standard.set(hapticsEnabled, forKey: "hapticsEnabled") }
    }
    @Published var notificationsEnabled: Bool {
        didSet { UserDefaults.standard.set(notificationsEnabled, forKey: "notificationsEnabled") }
    }
    @Published var retention: DataRetentionOption {
        didSet { UserDefaults.standard.set(retention.rawValue, forKey: "dataRetention") }
    }

    init() {
        self.hapticsEnabled = UserDefaults.standard.object(forKey: "hapticsEnabled") == nil
            ? true
            : UserDefaults.standard.bool(forKey: "hapticsEnabled")
        self.notificationsEnabled = UserDefaults.standard.bool(forKey: "notificationsEnabled")
        let raw = UserDefaults.standard.string(forKey: "dataRetention") ?? DataRetentionOption.days90.rawValue
        self.retention = DataRetentionOption(rawValue: raw) ?? .days90
    }

    /// Clears every piece of app data: history, manual entries, Keychain, UserDefaults keys.
    func deleteAllAppData() {
        TestHistoryStore.shared.clearAll()
        UsageStore.shared.clearAll()
        ProfileStore.shared.deleteProfile()
        PlanStore.shared.delete()
        NetworkHistoryStore.shared.clearAll()
        SharedSnapshotStore.clear()
        KeychainHelper.shared.deleteAll()
        let keys = ["hasCompletedOnboarding", "appearance", "hapticsEnabled",
                    "notificationsEnabled", "dataRetention", "usageAlertThresholdMB",
                    "simPhoneNumberKeychainRef", "pendingRoute",
                    "hotspotPreferredMethod", "hotspotSetupNotes",
                    "hotspotConfirmedOn", "hotspotPasswordChecked"]
        for key in keys { UserDefaults.standard.removeObject(forKey: key) }
        Task {
            await NotificationManager.shared.cancelWeeklySummary()
            await NotificationManager.shared.cancelBillingReminder()
        }
    }
}
