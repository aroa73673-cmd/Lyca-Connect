import AppIntents
import Foundation

enum IntentDataReader {
    static func lastResults() -> (download: SpeedTestResult?, upload: SpeedTestResult?) {
        guard let url = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent("speed-test-history.json"),
              let data = try? Data(contentsOf: url),
              let results = try? JSONDecoder().decode([SpeedTestResult].self, from: data) else {
            return (nil, nil)
        }
        let download = results.filter { $0.kind == .download }.max { $0.date < $1.date }
        let upload = results.filter { $0.kind == .upload }.max { $0.date < $1.date }
        return (download, upload)
    }
}

struct OpenHotspotAssistantIntent: AppIntent {
    static let title: LocalizedStringResource = "Open Hotspot Assistant"
    static let description = IntentDescription("Opens the guided Personal Hotspot assistant in Lyca Connect.")
    static let openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult {
        await AppRouter.schedule(route: "hotspot")
        return .result()
    }
}

struct OpenSpeedTestIntent: AppIntent {
    static let title: LocalizedStringResource = "Open Speed Test"
    static let description = IntentDescription("Opens the Network Lab where you choose a test size and approve data use before any test runs.")
    static let openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult {
        await AppRouter.schedule(route: "lab")
        return .result()
    }
}

struct OpenNetworkHistoryIntent: AppIntent {
    static let title: LocalizedStringResource = "Open Network History"
    static let description = IntentDescription("Opens the connectivity and diagnostics history recorded while the app was running.")
    static let openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult {
        await AppRouter.schedule(route: "history")
        return .result()
    }
}

struct DisplayLastSpeedTestIntent: AppIntent {
    static let title: LocalizedStringResource = "Display Last Speed Test"
    static let description = IntentDescription("Shows the most recent speed test measured by Lyca Connect.")
    static let openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let results = IntentDataReader.lastResults()
        let text: String
        if let download = results.download {
            let date = download.date.formatted(date: .abbreviated, time: .shortened)
            var parts = ["Last download: \(String(format: "%.1f", download.megabitsPerSecond)) Mbps on \(date)."]
            if let upload = results.upload {
                parts.append("Last upload: \(String(format: "%.1f", upload.megabitsPerSecond)) Mbps.")
            }
            parts.append("These are real measurements from tests you ran in Lyca Connect.")
            text = parts.joined(separator: " ")
        } else {
            text = "No speed test has been run yet. Open Lyca Connect to run one; the app asks before using mobile data."
        }
        return .result(dialog: IntentDialog(stringLiteral: text))
    }
}

struct RunNetworkDiagnosticsIntent: AppIntent {
    static let title: LocalizedStringResource = "Run Network Diagnostics"
    static let description = IntentDescription("Checks connectivity, internet reachability, DNS and HTTPS, then reports measured evidence.")
    static let openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let report = await AdvisorEngine.run()
        let failed = report.steps.filter { $0.measured && $0.passed == false }
        let details: String
        if failed.isEmpty {
            details = "All measured checks passed."
        } else {
            details = failed.map { "\($0.title): \($0.evidence)" }.joined(separator: " ")
        }
        let dialog = "\(report.recommendation) \(details)"
        return .result(dialog: IntentDialog(stringLiteral: dialog))
    }
}

struct LycaConnectShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: RunNetworkDiagnosticsIntent(),
            phrases: [
                "Run network diagnostics in \(.applicationName)",
                "Check my connection with \(.applicationName)"
            ],
            shortTitle: "Run Diagnostics",
            systemImageName: "waveform.path.ecg"
        )
        AppShortcut(
            intent: DisplayLastSpeedTestIntent(),
            phrases: [
                "Show last speed test in \(.applicationName)"
            ],
            shortTitle: "Last Speed Test",
            systemImageName: "speedometer"
        )
        AppShortcut(
            intent: OpenSpeedTestIntent(),
            phrases: [
                "Open speed test in \(.applicationName)"
            ],
            shortTitle: "Open Speed Test",
            systemImageName: "arrow.up.arrow.down.circle"
        )
        AppShortcut(
            intent: OpenHotspotAssistantIntent(),
            phrases: [
                "Open hotspot assistant in \(.applicationName)"
            ],
            shortTitle: "Hotspot Assistant",
            systemImageName: "personalhotspot"
        )
        AppShortcut(
            intent: OpenNetworkHistoryIntent(),
            phrases: [
                "Open network history in \(.applicationName)"
            ],
            shortTitle: "Network History",
            systemImageName: "clock.arrow.circlepath"
        )
    }
}
