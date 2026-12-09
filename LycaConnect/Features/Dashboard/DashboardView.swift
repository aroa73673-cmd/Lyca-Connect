import SwiftUI

struct DashboardView: View {
    @StateObject private var viewModel = DashboardViewModel()
    @StateObject private var reachability = ReachabilityMonitor()
    @State private var showingDataExplainer = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    connectionCard
                    carrierCard
                    smartToolsCard
                    LCUnavailableView(
                        title: "Signal strength",
                        explanation: "iOS does not expose signal strength (dBm or a bars value) to third-party apps, so this app cannot show it."
                    )
                    lastTestCard
                    quickActions
                    Button("About this data") { showingDataExplainer = true }
                        .foregroundStyle(LCColors.cyan)
                        .accessibilityLabel("About this data")
                }
                .padding()
            }
            .background(LCColors.background)
            .navigationTitle("Lyca Connect")
            .sheet(isPresented: $showingDataExplainer) { dataExplainer }
            .onAppear {
                viewModel.refresh()
                SharedSnapshotStore.updateSpeed(
                    downloadMbps: viewModel.lastDownload?.megabitsPerSecond,
                    uploadMbps: viewModel.lastUpload?.megabitsPerSecond,
                    lastTestDate: viewModel.lastDownload?.date,
                    measuredTotalBytes: TestHistoryStore.shared.totalMeasuredBytes
                )
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Home")
                .font(LCTypography.largeTitle())
            Text("Your Lyca Mobile connection")
                .foregroundStyle(LCColors.textSecondary)
        }
        .foregroundStyle(LCColors.textPrimary)
    }

    private var connectionCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Connection")
                HStack {
                    Image(systemName: reachability.status == .connected ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundStyle(reachability.status == .connected ? LCColors.success : LCColors.danger)
                    Text(reachability.status.rawValue)
                        .font(.headline)
                }
                HStack {
                    Text("Interface")
                        .foregroundStyle(LCColors.textSecondary)
                    Spacer()
                    Text(reachability.interfaceDescription)
                }
                .font(.subheadline)
                if reachability.isExpensive {
                    Text("This connection is metered (cellular data). Speed tests use mobile data.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.warning)
                }
            }
        }
    }

    private var carrierCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Carrier")
                row(label: "Carrier", value: viewModel.carrierInfo?.carrierName ?? "Not available")
                row(label: "Network", value: viewModel.carrierInfo?.radioAccessTechnology ?? "Not available")
                if let country = viewModel.carrierInfo?.isoCountryCode {
                    row(label: "Country", value: country.uppercased())
                }
                Text("Carrier details come from iOS (CoreTelephony). If a value shows as “Not available”, iOS did not provide it.")
                    .font(.footnote)
                    .foregroundStyle(LCColors.textMuted)
            }
        }
    }

    private var smartToolsCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 10) {
                LCSectionHeader(title: "Smart tools")
                NavigationLink(destination: NetworkIntelligenceView()) {
                    smartToolRow(title: "Network Intelligence",
                                 subtitle: "Recorded uptime and diagnostics",
                                 icon: "waveform.path.ecg")
                }
                Divider().overlay(Color.white.opacity(0.12))
                NavigationLink(destination: ConnectionAdvisorView()) {
                    smartToolRow(title: "Connection Advisor",
                                 subtitle: "Run measured connectivity checks",
                                 icon: "stethoscope")
                }
                Divider().overlay(Color.white.opacity(0.12))
                NavigationLink(destination: TelecomConnectView()) {
                    smartToolRow(title: "UK Numbers & eSIM",
                                 subtitle: "Free UK number and eSIM routes",
                                 icon: "at")
                }
            }
        }
    }

    private func smartToolRow(title: String, subtitle: String, icon: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(LCColors.cyan)
                .frame(width: 26)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.bold())
                    .foregroundStyle(LCColors.textPrimary)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(LCColors.textSecondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(LCColors.textMuted)
        }
    }

    private var lastTestCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Last speed test")
                if let download = viewModel.lastDownload {
                    HStack {
                        LCStatTile(label: "Download", value: Formatters.megabitsPerSecond(download.megabitsPerSecond),
                                   footnote: Formatters.date(download.date), icon: "arrow.down.circle")
                        if let upload = viewModel.lastUpload {
                            LCStatTile(label: "Upload", value: Formatters.megabitsPerSecond(upload.megabitsPerSecond),
                                       footnote: Formatters.date(upload.date), icon: "arrow.up.circle")
                        }
                    }
                } else {
                    Text("No test yet")
                        .font(.headline)
                    Text("Run your first speed test in the Lab tab. Results are real measurements from tests you run.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.textSecondary)
                }
            }
        }
    }

    private var quickActions: some View {
        VStack(spacing: 12) {
            NavigationLink(destination: HotspotView()) {
                Label("Set up Personal Hotspot", systemImage: "personalhotspot")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(LCColors.cardElevated)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            NavigationLink(destination: NetworkLabView()) {
                Label("Open Network Lab", systemImage: "flask.fill")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(LCColors.brandGradient)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
    }

    private var dataExplainer: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("About this data")
                        .font(LCTypography.title())
                    explainerRow(title: "Provided by iOS",
                                 body: "Connection status, interface type (cellular or Wi-Fi) and carrier name come from iOS system frameworks.")
                    explainerRow(title: "Measured by this app",
                                 body: "Speed-test results are real measurements from tests you run in the Network Lab. Each test records how much data it used.")
                    explainerRow(title: "Entered by you",
                                 body: "Carrier usage figures in Analytics are numbers you type in yourself. The app never reads your total iPhone data usage.")
                    explainerRow(title: "Not available on iOS",
                                 body: "Signal strength, hotspot on/off state, connected hotspot devices and total cellular usage are not exposed to apps. This app shows an honest “Not available on iOS” instead of inventing a value.")
                }
                .padding()
            }
            .background(LCColors.background)
            .foregroundStyle(LCColors.textPrimary)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { showingDataExplainer = false }
                }
            }
        }
    }

    private func explainerRow(title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.headline)
            Text(body).font(.body).foregroundStyle(LCColors.textSecondary)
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
