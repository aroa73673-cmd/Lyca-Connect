import Foundation

struct ConnectivitySample: Codable, Identifiable, Sendable {
    let id: UUID
    let date: Date
    let isConnected: Bool
    let interface: String
    let isExpensive: Bool
    let radioTechnology: String?

    init(id: UUID = UUID(), date: Date = Date(), isConnected: Bool,
         interface: String, isExpensive: Bool, radioTechnology: String? = nil) {
        self.id = id
        self.date = date
        self.isConnected = isConnected
        self.interface = interface
        self.isExpensive = isExpensive
        self.radioTechnology = radioTechnology
    }
}

struct DiagnosticRecord: Codable, Identifiable, Sendable {
    let id: UUID
    let date: Date
    let latencyMilliseconds: Double?
    let jitterMilliseconds: Double?
    let dnsMilliseconds: Double?
    let httpsMilliseconds: Double?
    let httpsSucceeded: Bool
    let source: String

    init(id: UUID = UUID(), date: Date = Date(), latencyMilliseconds: Double? = nil,
         jitterMilliseconds: Double? = nil, dnsMilliseconds: Double? = nil,
         httpsMilliseconds: Double? = nil, httpsSucceeded: Bool, source: String) {
        self.id = id
        self.date = date
        self.latencyMilliseconds = latencyMilliseconds
        self.jitterMilliseconds = jitterMilliseconds
        self.dnsMilliseconds = dnsMilliseconds
        self.httpsMilliseconds = httpsMilliseconds
        self.httpsSucceeded = httpsSucceeded
        self.source = source
    }
}

struct UptimePoint: Identifiable, Sendable {
    let id: UUID
    let date: Date
    let percent: Double

    init(date: Date, percent: Double) {
        self.id = UUID()
        self.date = date
        self.percent = percent
    }
}

private struct NetworkHistoryFile: Codable {
    var samples: [ConnectivitySample]
    var diagnostics: [DiagnosticRecord]
}

@MainActor
final class NetworkHistoryStore: ObservableObject {
    static let shared = NetworkHistoryStore()

    @Published private(set) var samples: [ConnectivitySample] = []
    @Published private(set) var diagnostics: [DiagnosticRecord] = []

    private let fileName = "network-history.json"
    private let maxSamples = 1500
    private var lastRecordedAt: Date?
    private var lastRecordedConnected: Bool?
    private var lastRecordedInterface: String?

    private var fileURL: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent(fileName)
    }

    init() { load() }

    func load() {
        guard let url = fileURL, let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode(NetworkHistoryFile.self, from: data) else {
            return
        }
        samples = decoded.samples.sorted { $0.date < $1.date }
        diagnostics = decoded.diagnostics.sorted { $0.date < $1.date }
    }

    private func save() {
        guard let url = fileURL else { return }
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                                 withIntermediateDirectories: true)
        let file = NetworkHistoryFile(samples: samples, diagnostics: diagnostics)
        if let data = try? JSONEncoder().encode(file) {
            try? data.write(to: url, options: .atomic)
        }
    }

    func recordConnectivity(isConnected: Bool, interface: String, isExpensive: Bool,
                            radioTechnology: String?, now: Date = Date()) {
        if let lastRecordedAt,
           now.timeIntervalSince(lastRecordedAt) < 60,
           isConnected == lastRecordedConnected,
           interface == lastRecordedInterface {
            return
        }
        lastRecordedAt = now
        lastRecordedConnected = isConnected
        lastRecordedInterface = interface
        samples.append(ConnectivitySample(date: now, isConnected: isConnected,
                                          interface: interface, isExpensive: isExpensive,
                                          radioTechnology: radioTechnology))
        samples.sort { $0.date < $1.date }
        if samples.count > maxSamples {
            samples.removeFirst(samples.count - maxSamples)
        }
        save()
    }

    func recordDiagnostics(_ record: DiagnosticRecord) {
        diagnostics.append(record)
        diagnostics.sort { $0.date < $1.date }
        if diagnostics.count > 500 {
            diagnostics.removeFirst(diagnostics.count - 500)
        }
        save()
    }

    func clearAll() {
        samples = []
        diagnostics = []
        lastRecordedAt = nil
        lastRecordedConnected = nil
        lastRecordedInterface = nil
        if let url = fileURL { try? FileManager.default.removeItem(at: url) }
    }

    func prune(retentionDays: Int?) {
        guard let days = retentionDays else { return }
        let cutoff = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        samples.removeAll { $0.date < cutoff }
        diagnostics.removeAll { $0.date < cutoff }
        save()
    }

    var lastDiagnostic: DiagnosticRecord? { diagnostics.last }

    var lastDisconnectDate: Date? {
        samples.sorted { $0.date > $1.date }.first { !$0.isConnected }?.date
    }

    static func uptimePercent(samples: [ConnectivitySample], since: Date) -> Double? {
        let relevant = samples.filter { $0.date >= since }
        guard !relevant.isEmpty else { return nil }
        let connected = relevant.filter(\.isConnected).count
        return Double(connected) / Double(relevant.count) * 100.0
    }

    static func hourlyUptime(samples: [ConnectivitySample], hours: Int = 24,
                             now: Date = Date(), calendar: Calendar = .current) -> [UptimePoint] {
        guard hours > 0 else { return [] }
        let cutoff = now.addingTimeInterval(-Double(hours) * 3600)
        var buckets: [Date: (connected: Int, total: Int)] = [:]
        for sample in samples where sample.date >= cutoff && sample.date <= now {
            let hour = calendar.dateInterval(of: .hour, for: sample.date)?.start ?? sample.date
            var bucket = buckets[hour] ?? (0, 0)
            bucket.total += 1
            if sample.isConnected { bucket.connected += 1 }
            buckets[hour] = bucket
        }
        return buckets.map { key, value in
            UptimePoint(date: key, percent: Double(value.connected) / Double(max(value.total, 1)) * 100.0)
        }
        .sorted { $0.date < $1.date }
    }

    static func failureCount(samples: [ConnectivitySample]) -> Int {
        let sorted = samples.sorted { $0.date < $1.date }
        var count = 0
        for (previous, current) in zip(sorted, sorted.dropFirst())
        where previous.isConnected && !current.isConnected {
            count += 1
        }
        return count
    }

    static func averageLatency(samples: [DiagnosticRecord], since: Date) -> Double? {
        let values = samples.filter { $0.date >= since }.compactMap(\.latencyMilliseconds)
        guard !values.isEmpty else { return nil }
        return values.reduce(0, +) / Double(values.count)
    }
}
