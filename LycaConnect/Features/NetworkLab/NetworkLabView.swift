import Charts
import SwiftUI

struct NetworkLabView: View {
    @StateObject private var viewModel = NetworkLabViewModel()
    @State private var selectedSize: SpeedTestSize = .medium
    @State private var selectedEndpoint: SpeedTestEndpoint = .cloudflare
    @State private var showingFullDisclosure = false
    @State private var showingDownloadDisclosure = false
    @State private var showingUploadDisclosure = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Network Lab")
                        .font(LCTypography.largeTitle())
                        .foregroundStyle(LCColors.textPrimary)

                    Text("Every result here is a real measurement from a test you start. Nothing is simulated.")
                        .font(.body)
                        .foregroundStyle(LCColors.textSecondary)

                    setupCard
                    fullTestCard

                    if viewModel.isRunning {
                        runningCard
                    }

                    if let error = viewModel.errorMessage {
                        Text(error)
                            .font(.footnote)
                            .foregroundStyle(LCColors.danger)
                            .padding()
                            .background(LCColors.card)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    downloadCard
                    uploadCard
                    latencyCard
                    historyCard
                }
                .padding()
            }
            .background(LCColors.background)
        }
    }

    private var setupCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 10) {
                LCSectionHeader(title: "Test setup")
                Picker("Test size", selection: $selectedSize) {
                    ForEach(SpeedTestSize.allCases) { size in
                        Text(size.displayName).tag(size)
                    }
                }
                .pickerStyle(.segmented)
                Picker("Server", selection: $selectedEndpoint) {
                    ForEach(SpeedTestEndpoint.allCases) { endpoint in
                        Text(endpoint.displayName).tag(endpoint)
                    }
                }
                row(label: "Download about", value: Formatters.bytes(selectedEndpoint.estimatedDownloadBytes(for: selectedSize)))
                row(label: "Upload about", value: selectedEndpoint.supportsUpload
                    ? Formatters.bytes(selectedEndpoint.estimatedUploadBytes(for: selectedSize))
                    : "Not available")
                row(label: "Estimated total", value: Formatters.bytes(selectedEndpoint.estimatedTotalBytes(for: selectedSize)))
                Text("The estimate is shown before you approve a test. Actual transferred bytes are measured and displayed with each result; OVH serves fixed-size files, so its bytes can differ from the estimate.")
                    .font(.footnote)
                    .foregroundStyle(LCColors.textMuted)
                if !selectedEndpoint.supportsUpload {
                    Text("The OVH proof server is download-only. Choose Cloudflare to measure upload.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.warning)
                }
            }
        }
    }

    private var fullTestCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Full test")
                Text(selectedEndpoint.supportsUpload
                     ? "Runs a download test, then an upload test, and stores both real measurements."
                     : "Runs a download test and stores the real measurement.")
                    .font(.footnote)
                    .foregroundStyle(LCColors.textSecondary)
                LCButton(title: selectedEndpoint.supportsUpload ? "Run Full Test" : "Run Download Test",
                         style: .primary) {
                    showingFullDisclosure = true
                }
                .disabled(viewModel.isRunning)
                .confirmationDialog(Text(fullDisclosureTitle), isPresented: $showingFullDisclosure, titleVisibility: .visible) {
                    Button("Start Test") {
                        viewModel.runFullTest(size: selectedSize, endpoint: selectedEndpoint)
                    }
                    Button("Cancel", role: .cancel) {}
                } message: {
                    Text(fullDisclosureMessage)
                }
            }
        }
    }

    private var downloadCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Download speed test")
                Text("Downloads about \(Formatters.bytes(selectedEndpoint.estimatedDownloadBytes(for: selectedSize))) from \(selectedEndpoint.host) and measures the real speed.")
                    .font(.footnote)
                    .foregroundStyle(LCColors.textSecondary)
                if let result = viewModel.lastDownloadResult {
                    LCGaugeView(valueMbps: result.megabitsPerSecond, maxMbps: 200)
                    Text("Data used by this test: \(Formatters.bytes(result.bytesTransferred)) in \(String(format: "%.1f", result.durationSeconds)) s")
                        .font(.footnote)
                        .foregroundStyle(LCColors.textMuted)
                }
                LCButton(title: "Run Download Test", style: .primary) {
                    showingDownloadDisclosure = true
                }
                .disabled(viewModel.isRunning)
                .confirmationDialog(Text(downloadDisclosureTitle), isPresented: $showingDownloadDisclosure, titleVisibility: .visible) {
                    Button("Start Test") {
                        viewModel.runDownload(size: selectedSize, endpoint: selectedEndpoint)
                    }
                    Button("Cancel", role: .cancel) {}
                } message: {
                    Text(downloadDisclosureMessage)
                }
            }
        }
    }

    private var uploadCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Upload speed test")
                if selectedEndpoint.supportsUpload {
                    Text("Uploads about \(Formatters.bytes(selectedEndpoint.estimatedUploadBytes(for: selectedSize))) of generated data to \(selectedEndpoint.host) and measures the real speed.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.textSecondary)
                    if let result = viewModel.lastUploadResult {
                        LCGaugeView(valueMbps: result.megabitsPerSecond, maxMbps: 100)
                        Text("Data used by this test: \(Formatters.bytes(result.bytesTransferred)) in \(String(format: "%.1f", result.durationSeconds)) s")
                            .font(.footnote)
                            .foregroundStyle(LCColors.textMuted)
                    }
                    LCButton(title: "Run Upload Test", style: .primary) {
                        showingUploadDisclosure = true
                    }
                    .disabled(viewModel.isRunning)
                    .confirmationDialog(Text(uploadDisclosureTitle), isPresented: $showingUploadDisclosure, titleVisibility: .visible) {
                        Button("Start Test") {
                            viewModel.runUpload(size: selectedSize, endpoint: selectedEndpoint)
                        }
                        Button("Cancel", role: .cancel) {}
                    } message: {
                        Text(uploadDisclosureMessage)
                    }
                } else {
                    Text("Upload tests require the Cloudflare endpoint. Select Cloudflare in Test setup to measure upload.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.textMuted)
                }
            }
        }
    }

    private var latencyCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Latency, DNS & HTTPS")
                Text("TCP connect latency (iOS does not allow ICMP ping from apps).")
                    .font(.footnote)
                    .foregroundStyle(LCColors.textSecondary)
                if let avg = PingService.averageMilliseconds(viewModel.pingSamplesCloudflare) {
                    row(label: "speed.cloudflare.com", value: Formatters.milliseconds(avg))
                }
                if let jitter = PingService.jitterMilliseconds(viewModel.pingSamplesCloudflare) {
                    row(label: "Jitter", value: Formatters.milliseconds(jitter))
                }
                if let avg = PingService.averageMilliseconds(viewModel.pingSamplesOneOne) {
                    row(label: "1.1.1.1", value: Formatters.milliseconds(avg))
                }
                if let dns = viewModel.dnsResult {
                    row(label: "DNS (\(dns.host))",
                        value: dns.succeeded ? "OK · \(Formatters.milliseconds(dns.milliseconds ?? 0))" : "Failed")
                }
                if let https = viewModel.httpsResult {
                    row(label: "HTTPS (cloudflare.com)",
                        value: https.succeeded ? "HTTP \(https.statusCode ?? 0) · \(Formatters.milliseconds(https.milliseconds ?? 0))" : "Failed")
                }
                LCButton(title: "Run Latency & Checks", style: .secondary) {
                    viewModel.runPingAndChecks()
                }
                .disabled(viewModel.isRunning)
            }
        }
    }

    private var historyCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Test history")
                if viewModel.history.isEmpty {
                    Text("No tests yet. Results are stored on this device only.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.textSecondary)
                } else {
                    if viewModel.history.count >= 2 {
                        chart
                    }
                    ForEach(viewModel.history) { result in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(result.kind.rawValue.capitalized)
                                    .font(.subheadline.bold())
                                Text(Formatters.date(result.date))
                                    .font(.caption)
                                    .foregroundStyle(LCColors.textMuted)
                            }
                            Spacer()
                            VStack(alignment: .trailing) {
                                Text(Formatters.megabitsPerSecond(result.megabitsPerSecond))
                                    .font(.subheadline.bold())
                                Text(Formatters.bytes(result.bytesTransferred))
                                    .font(.caption)
                                    .foregroundStyle(LCColors.textMuted)
                            }
                        }
                        .swipeActions {
                            Button("Delete", role: .destructive) {
                                viewModel.deleteResult(result)
                            }
                        }
                    }
                    ShareLink(item: Formatters.csvForTests(viewModel.history),
                              preview: SharePreview("Speed test history (CSV)")) {
                        Label("Share History (CSV)", systemImage: "square.and.arrow.up")
                    }
                    .foregroundStyle(LCColors.cyan)
                    Button("Clear History", role: .destructive) {
                        viewModel.clearHistory()
                    }
                }
            }
        }
    }

    private var chart: some View {
        let recent = Array(viewModel.history.prefix(12)).reversed()
        return Chart(Array(recent)) { result in
            BarMark(
                x: .value("Date", result.date),
                y: .value("Mbps", result.megabitsPerSecond)
            )
            .foregroundStyle(result.kind == .download ? LCColors.electricBlue : LCColors.purple)
        }
        .frame(height: 160)
        .accessibilityLabel("Bar chart of the last twelve measured speeds")
    }

    private var runningCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                Text(viewModel.progressLabel)
                    .font(.headline)
                ProgressView(value: viewModel.progress)
                    .tint(LCColors.cyan)
                    .accessibilityLabel(viewModel.progressLabel)
                LCButton(title: "Cancel Test", style: .destructive) {
                    viewModel.cancel()
                }
            }
        }
    }

    private var downloadEstimateText: String {
        Formatters.bytes(selectedEndpoint.estimatedDownloadBytes(for: selectedSize))
    }

    private var uploadEstimateText: String {
        Formatters.bytes(selectedEndpoint.estimatedUploadBytes(for: selectedSize))
    }

    private var fullEstimateText: String {
        Formatters.bytes(selectedEndpoint.estimatedTotalBytes(for: selectedSize))
    }

    private var fullDisclosureTitle: String {
        "This test uses about \(fullEstimateText) of mobile data"
    }

    private var fullDisclosureMessage: String {
        if selectedEndpoint.supportsUpload {
            return "Downloads \(downloadEstimateText) and uploads \(uploadEstimateText) using \(selectedEndpoint.host). Continue?"
        }
        return "Downloads \(downloadEstimateText) from \(selectedEndpoint.host). Continue?"
    }

    private var downloadDisclosureTitle: String {
        "This test uses about \(downloadEstimateText) of mobile data"
    }

    private var downloadDisclosureMessage: String {
        "The download test fetches about \(downloadEstimateText) from \(selectedEndpoint.host). Continue?"
    }

    private var uploadDisclosureTitle: String {
        "This test uses about \(uploadEstimateText) of mobile data"
    }

    private var uploadDisclosureMessage: String {
        "The upload test sends about \(uploadEstimateText) to \(selectedEndpoint.host). Continue?"
    }

    private func row(label: String, value: String) -> some View {
        HStack {
            Text(label).foregroundStyle(LCColors.textSecondary)
            Spacer()
            Text(value).fontWeight(.semibold)
        }
        .font(.subheadline)
    }
}
