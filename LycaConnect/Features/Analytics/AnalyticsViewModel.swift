import Foundation

enum AnalyticsRange: String, CaseIterable, Identifiable {
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly"

    var id: String { rawValue }
}

struct DailyUsagePoint: Identifiable {
    let id = UUID()
    let date: Date
    let megabytes: Double
    let source: Source

    enum Source: String {
        case measured = "Measured by this app"
        case entered = "Entered by you"
    }
}

@MainActor
final class AnalyticsViewModel: ObservableObject {
    @Published var range: AnalyticsRange = .daily
    @Published private(set) var measuredPoints: [DailyUsagePoint] = []
    @Published private(set) var enteredPoints: [DailyUsagePoint] = []
    @Published var alertThresholdMB: Double = 0
    @Published var newEntryDate = Date()
    @Published var newEntryAmount = ""
    @Published var newEntryUnit = "MB"
    @Published var newEntryNote = ""

    init() {
        alertThresholdMB = UserDefaults.standard.double(forKey: "usageAlertThresholdMB")
        refresh()
    }

    func refresh() {
        let measured = TestHistoryStore.measuredBytesByDay(TestHistoryStore.shared.results)
        measuredPoints = measured.map {
            DailyUsagePoint(date: $0.key, megabytes: Double($0.value) / 1_000_000.0, source: .measured)
        }.sorted { $0.date < $1.date }

        let entered = UsageStore.sumByDay(UsageStore.shared.entries)
        enteredPoints = entered.map {
            DailyUsagePoint(date: $0.key, megabytes: $0.value, source: .entered)
        }.sorted { $0.date < $1.date }
    }

    var measuredTotalMB: Double { measuredPoints.map(\.megabytes).reduce(0, +) }
    var enteredTotalMB: Double { enteredPoints.map(\.megabytes).reduce(0, +) }

    var isOverAlertThreshold: Bool {
        alertThresholdMB > 0 && enteredTotalMB >= alertThresholdMB
    }

    func saveThreshold() {
        UserDefaults.standard.set(alertThresholdMB, forKey: "usageAlertThresholdMB")
    }

    func addManualEntry() {
        guard let amount = Double(newEntryAmount), amount > 0 else { return }
        let megabytes = newEntryUnit == "GB" ? amount * 1024.0 : amount
        UsageStore.shared.add(ManualUsageEntry(date: newEntryDate, megabytes: megabytes, note: newEntryNote))
        newEntryAmount = ""
        newEntryNote = ""
        refresh()
    }

    func deleteEntry(_ entry: ManualUsageEntry) {
        UsageStore.shared.delete(entry)
        refresh()
    }

    /// Points filtered to the selected range window.
    func points(for source: DailyUsagePoint.Source) -> [DailyUsagePoint] {
        let all = source == .measured ? measuredPoints : enteredPoints
        let days: Int
        switch range {
        case .daily: days = 7
        case .weekly: days = 28
        case .monthly: days = 90
        }
        let cutoff = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        return all.filter { $0.date >= cutoff }
    }
}
