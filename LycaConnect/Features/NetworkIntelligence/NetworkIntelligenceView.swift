import Charts
import SwiftUI

struct NetworkIntelligenceView: View {
    @StateObject private var reachability = ReachabilityMonitor()
    @State private var samples: [ConnectivitySample] = []
    @State private var diagnostics: [DiagnosticRecord] = []
    @State private var range: IntelligenceRange = .day
    @State private var radioTechnology: String?

    private enum IntelligenceRange: String, CaseIterable, Identifiable {
        case day, week, month

        var id: String { rawValue }

        var title: String {
            switch self {
            case .day: return "24 hours"
            case .week: return "7 days"
            case .month: return "30 days"
            }
        }

        var hours: Int {
            switch self {
            case .day: return 24
            case .week: return 24 * 7
            case .month: return 24 * 30
            }
        }

        var interval: TimeInterval { TimeInterval(hours) * 3600 }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Network Intelligence")
                    .font(LCTypography.largeTitle())
                    .foregroundStyle(LCColors.textPrimary)
                Text("Uptime and diagnostics are recorded on this iPhone while the app is running. iOS does not allow background network monitoring, so gaps in history are honest gaps.")
                    .font(.body)
                    .foregroundStyle(LCColors.textSecondary)

                liveCard
                summaryGrid
                uptimeCard
                diagnosticsCard
                scopeCard
            }
            .padding()
        }
        .background(LCColors.background)
        .navigationTitle("Network Intelligence")
        .onAppear(perform: refresh)
    }

    private var liveCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Right now")
                HStack(spacing: 8) {
                    Image(systemName: reachability.status == .connected ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundStyle(reachability.status == .connected ? LCColors.success : LCColors.danger)
                    Text(reachability.status.rawValue)
                        .font(.headline)
                }
                row(label: "Interface", value: reachability.interfaceDescription)
                row(label: "Radio", value: radioTechnology ?? "Not available")
                if reachability.isExpensive {
                    Text("Metered connection (cellular).")
                        .font(.footnote)
                        .foregroundStyle(LCColors.warning)
                }
            }
        }
    }

    private var summaryGrid: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                LCStatTile(label: "Uptime",
                           value: uptimeText,
                           footnote: "From recorded samples in \(range.title.lowercased())",
                           icon: "clock.badge.checkmark")
                LCStatTile(label: "Disconnects",
                           value: "\(NetworkHistoryStore.failureCount(samples: samples))",
                           footnote: "Recorded transitions while the app ran",
                           icon: "wifi.exclamationmark")
            }
            HStack(spacing: 12) {
                LCStatTile(label: "Avg latency",
                           value: latencyText,
                           footnote: "Advisor checks in the last 7 days",
                           icon: "speedometer")
                LCStatTile(label: "Last disconnect",
                           value: lastDisconnectText,
                           footnote: "Only while Lyca Connect was running",
                           icon: "clock.arrow.circlepath")
            }
        }
    }

    private var uptimeCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 12) {
                LCSectionHeader(title: "Uptime history")
                Picker("Range", selection: $range) {
                    ForEach(IntelligenceRange.allCases) { item in
                        Text(item.title).tag(item)
                    }
                }
                .pickerStyle(.segmented)
                let points = NetworkHistoryStore.hourlyUptime(samples: samples, hours: range.hours)
                if points.isEmpty {
                    Text("No connectivity samples in this range yet. Open the app while connected to start recording.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.textMuted)
                } else {
                    Chart(points) { point in
                        LineMark(
                            x: .value("Time", point.date),
                            y: .value("Uptime %", point.percent)
                        )
                        .foregroundStyle(LCColors.cyan)
                        PointMark(
                            x: .value("Time", point.date),
                            y: .value("Uptime %", point.percent)
                        )
                        .foregroundStyle(LCColors.electricBlue)
                        .symbolSize(10)
                    }
                    .chartYScale(domain: 0...100)
                    .frame(height: 180)
                    .accessibilityLabel("Line chart of recorded connection uptime percentage")
                    Text("Each point is the share of recorded samples that were connected during that hour. It is not a carrier availability figure.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.textMuted)
                }
            }
        }
    }

    private var diagnosticsCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 10) {
                LCSectionHeader(title: "Diagnostics history")
                if diagnostics.isEmpty {
                    Text("No advisor runs recorded yet. Run Connection Advisor to add a measured entry.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.textMuted)
                } else {
                    ForEach(diagnostics.suffix(10).reversed()) { record in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(record.source)
                                    .font(.subheadline.bold())
                                    .foregroundStyle(LCColors.textPrimary)
                                Spacer()
                                Text(record.httpsSucceeded ? "HTTPS OK" : "HTTPS failed")
                                    .font(.caption2.bold())
                                    .foregroundStyle(record.httpsSucceeded ? LCColors.success : LCColors.danger)
                            }
                            Text(Formatters.date(record.date))
                                .font(.caption)
                                .foregroundStyle(LCColors.textMuted)
                            HStack(spacing: 12) {
                                metric("Latency", record.latencyMilliseconds)
                                metric("Jitter", record.jitterMilliseconds)
                                metric("DNS", record.dnsMilliseconds)
                            }
                        }
                        if record.id != diagnostics.suffix(10).reversed().last?.id {
                            Divider().overlay(Color.white.opacity(0.12))
                        }
                    }
                }
            }
        }
    }

    private var scopeCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "What this can and cannot see")
                LCBulletRow(text: "Measured: this iPhone's network path, internet reachability, DNS, HTTPS and latency while the app runs.")
                LCBulletRow(text: "Not visible: whether Personal Hotspot is on, which devices are connected, or how much data they use.")
                LCBulletRow(text: "Not visible: your total carrier usage or signal strength. iOS does not expose them to apps.")
                LCBulletRow(text: "If another device fails to connect, use Multi-Device Setup for guided steps.")
            }
        }
    }

    private var uptimeText: String {
        guard let percent = NetworkHistoryStore.uptimePercent(samples: samples,
                                                              since: Date().addingTimeInterval(-range.interval)) else {
            return "No data"
        }
        return String(format: "%.0f%%", percent)
    }

    private var latencyText: String {
        guard let latency = NetworkHistoryStore.averageLatency(samples: diagnostics,
                                                               since: Date().addingTimeInterval(-7 * 86400)) else {
            return "No data"
        }
        return Formatters.milliseconds(latency)
    }

    private var lastDisconnectText: String {
        guard let date = samples.sorted(by: { $0.date > $1.date }).first(where: { !$0.isConnected })?.date else {
            return "None recorded"
        }
        return Formatters.date(date)
    }

    private func metric(_ label: String, _ value: Double?) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(label)
                .font(.caption2)
                .foregroundStyle(LCColors.textMuted)
            Text(value.map(Formatters.milliseconds) ?? "—")
                .font(.caption.bold())
                .foregroundStyle(LCColors.textSecondary)
        }
    }

    private func row(label: String, value: String) -> some View {
        HStack {
            Text(label).foregroundStyle(LCColors.textSecondary)
            Spacer()
            Text(value).fontWeight(.semibold)
        }
        .font(.subheadline)
    }

    private func refresh() {
        samples = NetworkHistoryStore.shared.samples
        diagnostics = NetworkHistoryStore.shared.diagnostics
        radioTechnology = CarrierInfoProvider().current().radioAccessTechnology
    }
}
