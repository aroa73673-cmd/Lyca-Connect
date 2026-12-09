import Foundation
import UserNotifications

/// Local notifications only: one weekly summary, scheduled on-device.
/// No push, no server, no data leaves the device.
@MainActor
final class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    private let weeklyIdentifier = "weekly-summary"

    func requestAuthorization() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
        } catch {
            return false
        }
    }

    func scheduleWeeklySummary() async {
        let content = UNMutableNotificationContent()
        content.title = "Lyca Connect — Weekly Summary"
        content.body = "Open Lyca Connect to review your recent speed tests and usage."
        var dateComponents = DateComponents()
        dateComponents.weekday = 2 // Monday
        dateComponents.hour = 9
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: weeklyIdentifier, content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }

    func cancelWeeklySummary() async {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [weeklyIdentifier])
    }
}
