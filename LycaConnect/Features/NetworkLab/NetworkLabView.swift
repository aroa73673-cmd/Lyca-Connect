import SwiftUI

struct NetworkLabView: View {
    @StateObject private var viewModel = NetworkLabViewModel()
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

                    // Download
                    LCCard {
                        VStack(alignment: .leading, spacing: 8) {
                            LCSectionHeader(title: "Download speed test")
                            Text("Downloads about 25 MB from Cloudflare and measures the real speed.")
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
                        }
                    }
                    .confirmationDialog("This test uses about 25 MB of mobile data", isPresented: $showingDownloadDisclosure, titleVisibility: .visible) {
                        Button("Start Test") { viewModel.runDownload() }
                        Button("Cancel", role: .cancel) {}
                    } message: {
                        Text("The download test fetches about 25 MB from speed.cloudflare.com. Continue?")
                    }

                    // Upload
                    LCCard {
                        VStack(alignment: .leading, spacing: 8) {
                            LCSectionHeader(title: "Upload speed test")
                            Text("Uploads about 10 MB of generated data to Cloudflare and measures the real speed.")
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
                        }
                    }
                    .confirmationDialog("This test uses about 10 MB of mobile data", isPresented: $showingUploadDisclosure, titleVisibility: .visible) {
                        Button("Start Test") { viewModel.runUpload() }
                        Button("Cancel", role: .cancel) {}
                    } message: {
                        Text("The upload test sends about 10 MB to speed.cloudflare.com. Continue?")
                    }

                    // Ping / DNS / HTTPS
                    LCCard {
                        VStack(alignment: .leading, spacing: 8) {
                            LCSectionHeader(title: "Latency, DNS & HTTPS")
                            Text("TCP connect latency (iOS does not allow ICMP ping from apps).")
                                .font(.footnote)
                                .foregroundStyle(LCColors.textSecondary)
                            if !viewModel.pingSamplesCloudflare.isEmpty {
                                if let avg = PingService.averageMilliseconds(viewModel.pingSamplesCloudflare) {
                                    row(label: "speed.cloudflare.com", value: Formatters.milliseconds(avg))
                                }
                            }
                            if !viewModel.pingSamplesOneOne.isEmpty {
                                if let avg = PingService.averageMilliseconds(viewModel.pingSamplesOneOne) {
                                    row(label: "1.1.1.1", value: Formatters.milliseconds(avg))
                                }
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

                    // History
                    LCCard {
                        VStack(alignment: .leading, spacing: 8) {
                            LCSectionHeader(title: "Test history")
                            if viewModel.history.isEmpty {
                                Text("No tests yet. Results are stored on this device only.")
                                    .font(.footnote)
                                    .foregroundStyle(LCColors.textSecondary)
                            } else {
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
                .padding()
            }
            .background(LCColors.background)
        }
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

    private func row(label: String, value: String) -> some View {
        HStack {
            Text(label).foregroundStyle(LCColors.textSecondary)
            Spacer()
            Text(value).fontWeight(.semibold)
        }
        .font(.subheadline)
    }
}
