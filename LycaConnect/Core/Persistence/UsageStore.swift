import Foundation

/// Manually entered carrier usage. Labelled "Entered by you" everywhere.
/// Never confused with measured or total iPhone usage.
struct ManualUsageEntry: Codable, Identifiable, Sendable {
    let id: UUID
    let date: Date
    let megabytes: Double
    let note: String

    init(id: UUID = UUID(), date: Date = Date(), megabytes: Double, note: String = "") {
        self.id = id
        self.date = date
        self.megabytes = megabytes
        self.note = note
    }
}

@MainActor
final class UsageStore: ObservableObject {
    static let shared = UsageStore()
    @Published private(set) var entries: [ManualUsageEntry] = []

    private let fileName = "manual-usage.json"

    private var fileURL: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent(fileName)
    }

    init() { load() }

    func load() {
        guard let url = fileURL, let data = try? Data(contentsOf: url) else { return }
        entries = (try? JSONDecoder().decode([ManualUsageEntry].self, from: data)) ?? []
    }

    func save() {
        guard let url = fileURL else { return }
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                                 withIntermediateDirectories: true)
        if let data = try? JSONEncoder().encode(entries) {
            try? data.write(to: url, options: .atomic)
        }
    }

    func add(_ entry: ManualUsageEntry) {
        entries.append(entry)
        entries.sort { $0.date < $1.date }
        save()
    }

    func delete(_ entry: ManualUsageEntry) {
        entries.removeAll { $0.id == entry.id }
        save()
    }

    func clearAll() {
        entries = []
        if let url = fileURL { try? FileManager.default.removeItem(at: url) }
    }

    /// Removes entries older than the retention window. Unlimited keeps everything.
    func prune(retentionDays: Int?) {
        guard let days = retentionDays else { return }
        let cutoff = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        entries.removeAll { $0.date < cutoff }
        save()
    }

    /// Total MB of entries within a date range (inclusive).
    func totalMegabytes(from start: Date, to end: Date) -> Double {
        entries.filter { $0.date >= start && $0.date <= end }
            .map(\.megabytes).reduce(0, +)
    }

    /// Sums entries by calendar day — used by Analytics charts.
    static func sumByDay(_ entries: [ManualUsageEntry]) -> [Date: Double] {
        var result: [Date: Double] = [:]
        let calendar = Calendar.current
        for entry in entries {
            let day = calendar.startOfDay(for: entry.date)
            result[day, default: 0] += entry.megabytes
        }
        return result
    }
}
