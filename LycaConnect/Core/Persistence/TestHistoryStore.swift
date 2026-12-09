import Foundation

@MainActor
final class TestHistoryStore: ObservableObject {
    static let shared = TestHistoryStore()
    @Published private(set) var results: [SpeedTestResult] = []

    private let fileName = "speed-test-history.json"

    private var fileURL: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent(fileName)
    }

    init() { load() }

    func load() {
        guard let url = fileURL, let data = try? Data(contentsOf: url) else { return }
        results = (try? JSONDecoder().decode([SpeedTestResult].self, from: data)) ?? []
    }

    func save() {
        guard let url = fileURL else { return }
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                                 withIntermediateDirectories: true)
        if let data = try? JSONEncoder().encode(results) {
            try? data.write(to: url, options: .atomic)
        }
    }

    func add(_ result: SpeedTestResult) {
        results.append(result)
        results.sort { $0.date > $1.date }
        save()
    }

    func delete(_ result: SpeedTestResult) {
        results.removeAll { $0.id == result.id }
        save()
    }

    func clearAll() {
        results = []
        if let url = fileURL { try? FileManager.default.removeItem(at: url) }
    }

    func prune(retentionDays: Int?) {
        guard let days = retentionDays else { return }
        let cutoff = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        results.removeAll { $0.date < cutoff }
        save()
    }

    var lastDownload: SpeedTestResult? {
        results.filter { $0.kind == .download }.max(by: { $0.date < $1.date })
    }

    var lastUpload: SpeedTestResult? {
        results.filter { $0.kind == .upload }.max(by: { $0.date < $1.date })
    }

    /// Total bytes the app itself measured during its own speed tests.
    var totalMeasuredBytes: Int64 {
        results.map(\.bytesTransferred).reduce(0, +)
    }

    /// Measured bytes grouped by calendar day — used by Analytics charts.
    static func measuredBytesByDay(_ results: [SpeedTestResult]) -> [Date: Int64] {
        var output: [Date: Int64] = [:]
        let calendar = Calendar.current
        for result in results {
            let day = calendar.startOfDay(for: result.date)
            output[day, default: 0] += result.bytesTransferred
        }
        return output
    }
}
