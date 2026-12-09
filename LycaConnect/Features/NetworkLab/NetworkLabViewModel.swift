import Foundation

enum LabPhase: Sendable {
    case idle
    case runningDownload
    case runningUpload
    case runningPing
    case runningChecks
    case done
}

@MainActor
final class NetworkLabViewModel: ObservableObject {
    @Published private(set) var phase: LabPhase = .idle
    @Published private(set) var progress: Double = 0
    @Published private(set) var progressLabel: String = ""
    @Published private(set) var lastDownloadResult: SpeedTestResult?
    @Published private(set) var lastUploadResult: SpeedTestResult?
    @Published private(set) var pingSamplesCloudflare: [PingSample] = []
    @Published private(set) var pingSamplesOneOne: [PingSample] = []
    @Published private(set) var dnsResult: DNSCheckResult?
    @Published private(set) var httpsResult: HTTPSCheckResult?
    @Published private(set) var errorMessage: String?
    @Published private(set) var history: [SpeedTestResult] = []

    private var currentTask: Task<Void, Never>?
    private let speedService = SpeedTestService()
    private let pingService = PingService()
    private let dnsService = DNSCheckService()

    init() {
        history = TestHistoryStore.shared.results
    }

    var isRunning: Bool {
        phase == .runningDownload || phase == .runningUpload
            || phase == .runningPing || phase == .runningChecks
    }

    func runDownload() {
        cancel()
        errorMessage = nil
        currentTask = Task {
            phase = .runningDownload
            progress = 0
            progressLabel = "Downloading 25 MB…"
            do {
                let result = try await speedService.runDownload { [weak self] value in
                    Task { @MainActor in self?.progress = value }
                }
                TestHistoryStore.shared.add(result)
                lastDownloadResult = result
                history = TestHistoryStore.shared.results
                progressLabel = "Done"
                phase = .done
            } catch let error as SpeedTestError {
                errorMessage = error.localizedDescription
                phase = .idle
            } catch {
                errorMessage = error.localizedDescription
                phase = .idle
            }
        }
    }

    func runUpload() {
        cancel()
        errorMessage = nil
        currentTask = Task {
            phase = .runningUpload
            progress = 0
            progressLabel = "Uploading 10 MB…"
            do {
                let result = try await speedService.runUpload { [weak self] value in
                    Task { @MainActor in self?.progress = value }
                }
                TestHistoryStore.shared.add(result)
                lastUploadResult = result
                history = TestHistoryStore.shared.results
                progressLabel = "Done"
                phase = .done
            } catch let error as SpeedTestError {
                errorMessage = error.localizedDescription
                phase = .idle
            } catch {
                errorMessage = error.localizedDescription
                phase = .idle
            }
        }
    }

    func runPingAndChecks() {
        cancel()
        errorMessage = nil
        currentTask = Task {
            phase = .runningPing
            progressLabel = "Measuring latency…"
            pingSamplesCloudflare = await pingService.measure(host: AppConfiguration.pingHostCloudflare)
            pingSamplesOneOne = await pingService.measure(host: AppConfiguration.pingHostOneOneOneOne)
            phase = .runningChecks
            progressLabel = "Checking DNS and HTTPS…"
            dnsResult = await dnsService.checkDNS(host: AppConfiguration.pingHostCloudflare)
            httpsResult = await dnsService.checkHTTPS(url: AppConfiguration.httpsCheckURL)
            progressLabel = "Done"
            phase = .done
        }
    }

    func cancel() {
        currentTask?.cancel()
        currentTask = nil
        if isRunning {
            phase = .idle
            progress = 0
            progressLabel = ""
        }
    }

    func deleteResult(_ result: SpeedTestResult) {
        TestHistoryStore.shared.delete(result)
        history = TestHistoryStore.shared.results
    }

    func clearHistory() {
        TestHistoryStore.shared.clearAll()
        history = []
        lastDownloadResult = nil
        lastUploadResult = nil
    }
}
