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
        runDownload(size: .large, endpoint: .cloudflare)
    }

    func runUpload() {
        runUpload(size: .large, endpoint: .cloudflare)
    }

    func runDownload(size: SpeedTestSize, endpoint: SpeedTestEndpoint) {
        cancel()
        errorMessage = nil
        let bytes = endpoint.estimatedDownloadBytes(for: size)
        currentTask = Task {
            phase = .runningDownload
            progress = 0
            progressLabel = "Downloading \(Formatters.bytes(bytes))…"
            do {
                let result = try await speedService.runDownload(endpoint: endpoint, bytes: bytes) { [weak self] value in
                    Task { @MainActor in self?.progress = value }
                }
                record(result)
                lastDownloadResult = result
                progressLabel = "Done"
                phase = .done
            } catch {
                fail(error)
            }
        }
    }

    func runUpload(size: SpeedTestSize, endpoint: SpeedTestEndpoint) {
        cancel()
        errorMessage = nil
        guard endpoint.supportsUpload else {
            errorMessage = SpeedTestError.endpointUnsupported.localizedDescription
            return
        }
        let bytes = endpoint.estimatedUploadBytes(for: size)
        currentTask = Task {
            phase = .runningUpload
            progress = 0
            progressLabel = "Uploading \(Formatters.bytes(bytes))…"
            do {
                let result = try await speedService.runUpload(endpoint: endpoint, bytes: bytes) { [weak self] value in
                    Task { @MainActor in self?.progress = value }
                }
                record(result)
                lastUploadResult = result
                progressLabel = "Done"
                phase = .done
            } catch {
                fail(error)
            }
        }
    }

    func runFullTest(size: SpeedTestSize, endpoint: SpeedTestEndpoint) {
        cancel()
        errorMessage = nil
        currentTask = Task {
            do {
                phase = .runningDownload
                progress = 0
                progressLabel = "Download test: \(Formatters.bytes(endpoint.estimatedDownloadBytes(for: size)))…"
                let download = try await speedService.runDownload(
                    endpoint: endpoint,
                    bytes: endpoint.estimatedDownloadBytes(for: size)
                ) { [weak self] value in
                    Task { @MainActor in self?.progress = value }
                }
                record(download)
                lastDownloadResult = download

                if endpoint.supportsUpload {
                    phase = .runningUpload
                    progress = 0
                    progressLabel = "Upload test: \(Formatters.bytes(endpoint.estimatedUploadBytes(for: size)))…"
                    let upload = try await speedService.runUpload(
                        endpoint: endpoint,
                        bytes: endpoint.estimatedUploadBytes(for: size)
                    ) { [weak self] value in
                        Task { @MainActor in self?.progress = value }
                    }
                    record(upload)
                    lastUploadResult = upload
                }

                progressLabel = "Done"
                phase = .done
            } catch {
                fail(error)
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
            if let https = httpsResult {
                NetworkHistoryStore.shared.recordDiagnostics(
                    DiagnosticRecord(
                        latencyMilliseconds: PingService.averageMilliseconds(pingSamplesCloudflare),
                        jitterMilliseconds: PingService.jitterMilliseconds(pingSamplesCloudflare),
                        dnsMilliseconds: dnsResult?.milliseconds,
                        httpsMilliseconds: https.milliseconds,
                        httpsSucceeded: https.succeeded,
                        source: "Network Lab"
                    )
                )
            }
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
        updateSnapshot()
    }

    func clearHistory() {
        TestHistoryStore.shared.clearAll()
        history = []
        lastDownloadResult = nil
        lastUploadResult = nil
        updateSnapshot()
    }

    private func record(_ result: SpeedTestResult) {
        TestHistoryStore.shared.add(result)
        history = TestHistoryStore.shared.results
        updateSnapshot()
    }

    private func fail(_ error: Error) {
        if let speedError = error as? SpeedTestError, case .cancelled = speedError {
            phase = .idle
            progress = 0
            progressLabel = ""
            return
        }
        errorMessage = error.localizedDescription
        phase = .idle
    }

    private func updateSnapshot() {
        SharedSnapshotStore.updateSpeed(
            downloadMbps: TestHistoryStore.shared.lastDownload?.megabitsPerSecond,
            uploadMbps: TestHistoryStore.shared.lastUpload?.megabitsPerSecond,
            lastTestDate: TestHistoryStore.shared.lastDownload?.date,
            measuredTotalBytes: TestHistoryStore.shared.totalMeasuredBytes
        )
    }
}
