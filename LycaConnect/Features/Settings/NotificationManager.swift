import Foundation
import UserNotifications

/// Local notifications only: one weekly summary, scheduled on-device.
/// No push, no server, no data leaves the device.
@MainActor
final class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    private let weeklyIdentifier = "weekly-summary"
    private let billingIdentifier = "billing-cycle-reminder"

    func requestAuthorization() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
        } catch {
            return false
        }
    }

    func scheduleWeeklySummary() async {
        let content = UNMutableNotificationContent()
        content.title = L10n.text("notification.weekly.title")
        content.body = L10n.text("notification.weekly.body")
        var dateComponents = DateComponents()
        dateComponents.weekday = 2
        dateComponents.hour = 9
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: weeklyIdentifier, content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }

    func cancelWeeklySummary() async {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [weeklyIdentifier])
    }

    func scheduleBillingReminder(dayOfMonth: Int) async {
        let content = UNMutableNotificationContent()
        content.title = L10n.text("notification.billing.title")
        content.body = L10n.text("notification.billing.body")
        var dateComponents = DateComponents()
        dateComponents.day = min(max(dayOfMonth, 1), 28)
        dateComponents.hour = 9
        dateComponents.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: billingIdentifier, content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }

    func cancelBillingReminder() async {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [billingIdentifier])
    }

    func cancelAllLocalNotifications() {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()
    }
}
