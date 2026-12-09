import SwiftUI

struct SecurityCenterView: View {
    @EnvironmentObject private var appState: AppState
    @State private var showingDeleteConfirmation = false
    @State private var deletedMessage: String?
    @State private var isChecking = false
    @State private var dnsResult: DNSCheckResult?
    @State private var httpsResult: HTTPSCheckResult?
    @State private var isExporting = false
    @State private var exportURL: URL?
    @State private var exportMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Security Center")
                    .font(LCTypography.largeTitle())
                    .foregroundStyle(LCColors.textPrimary)

                keychainCard
                checksCard
                exportCard
                explanationsCard
                deletionCard
            }
            .padding()
        }
        .background(LCColors.background)
        .navigationTitle("Security Center")
        .confirmationDialog("Delete all app data?", isPresented: $showingDeleteConfirmation, titleVisibility: .visible) {
            Button("Delete Everything", role: .destructive) {
                SecureExportService.deleteKey()
                appState.deleteAllAppData()
                exportURL = nil
                exportMessage = nil
                deletedMessage = "All app data deleted."
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This cannot be undone.")
        }
    }

    private var keychainCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Keychain")
                HStack {
                    Image(systemName: KeychainHelper.shared.hasPhoneNumber ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(KeychainHelper.shared.hasPhoneNumber ? LCColors.success : LCColors.textMuted)
                    Text(KeychainHelper.shared.hasPhoneNumber
                         ? "Phone number stored securely in the Keychain."
                         : "No phone number stored in the Keychain.")
                        .font(.body)
                }
                HStack {
                    Image(systemName: hasExportKey ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(hasExportKey ? LCColors.success : LCColors.textMuted)
                    Text(hasExportKey
                         ? "Encrypted-export key present on this device."
                         : "No encrypted-export key yet. It is created when you export.")
                        .font(.body)
                }
                Text("Items are kept in the iOS Keychain with device-only protection. Nothing is stored in UserDefaults and nothing is sent anywhere.")
                    .font(.footnote)
                    .foregroundStyle(LCColors.textSecondary)
            }
        }
    }

    private var checksCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Measured network security checks")
                Text("These checks make real DNS and HTTPS requests. iOS validates the TLS certificate chain. This is not a firewall, VPN or malware scan, and the app does not claim to have one.")
                    .font(.footnote)
                    .foregroundStyle(LCColors.textSecondary)
                if let dnsResult {
                    row(label: "DNS",
                        value: dnsResult.succeeded
                            ? "Resolved in \(Formatters.milliseconds(dnsResult.milliseconds ?? 0))"
                            : "Failed")
                }
                if let httpsResult {
                    row(label: "HTTPS",
                        value: httpsResult.succeeded
                            ? "HTTP \(httpsResult.statusCode ?? 0) in \(Formatters.milliseconds(httpsResult.milliseconds ?? 0))"
                            : "Failed")
                }
                LCButton(title: isChecking ? "Checking…" : "Run Security Checks", style: .secondary) {
                    runChecks()
                }
                .disabled(isChecking)
            }
        }
    }

    private var exportCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Encrypted export")
                Text("Creates a file encrypted with AES-GCM using a key held in this device's Keychain. It contains your plan details, speed-test results, manual entries and network history counts. Keep the exported file private.")
                    .font(.body)
                    .foregroundStyle(LCColors.textSecondary)
                LCButton(title: isExporting ? "Encrypting…" : "Create Encrypted Export", style: .secondary) {
                    createExport()
                }
                .disabled(isExporting)
                if let exportMessage {
                    Text(exportMessage)
                        .font(.footnote)
                        .foregroundStyle(LCColors.textSecondary)
                }
                if let exportURL {
                    ShareLink(item: exportURL,
                              preview: SharePreview("Encrypted Lyca Connect export")) {
                        Label("Share Encrypted File", systemImage: "square.and.arrow.up")
                    }
                    .foregroundStyle(LCColors.cyan)
                }
            }
        }
    }

    private var explanationsCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 10) {
                LCSectionHeader(title: "What this does and does not do")
                ForEach(ContentLibrary.securityExplanations) { item in
                    VStack(alignment: .leading, spacing: 3) {
                        Text(item.title)
                            .font(.subheadline.bold())
                            .foregroundStyle(LCColors.textPrimary)
                        Text(item.body)
                            .font(.footnote)
                            .foregroundStyle(LCColors.textSecondary)
                    }
                }
                Text("All network traffic from this app is HTTPS, and only to the speed-test and check endpoints (speed.cloudflare.com, proof.ovh.net, www.cloudflare.com, captive.apple.com, 1.1.1.1).")
                    .font(.footnote)
                    .foregroundStyle(LCColors.textMuted)
            }
        }
    }

    private var deletionCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Delete all app data")
                Text("Removes test history, manual usage entries, plan details, network history, SIM profile, stored phone number, export key and all app settings from this device.")
                    .font(.body)
                    .foregroundStyle(LCColors.textSecondary)
                LCButton(title: "Delete All App Data", style: .destructive) {
                    showingDeleteConfirmation = true
                }
                if let deletedMessage {
                    Text(deletedMessage)
                        .font(.footnote)
                        .foregroundStyle(LCColors.success)
                }
            }
        }
    }

    private var hasExportKey: Bool {
        KeychainHelper.shared.readSecret(account: SecureExportService.keyAccount) != nil
    }

    private func row(label: String, value: String) -> some View {
        HStack {
            Text(label).foregroundStyle(LCColors.textSecondary)
            Spacer()
            Text(value).fontWeight(.semibold)
        }
        .font(.subheadline)
    }

    private func runChecks() {
        guard !isChecking else { return }
        isChecking = true
        Task {
            let dns = await DNSCheckService().checkDNS(host: AppConfiguration.pingHostCloudflare)
            let https = await DNSCheckService().checkHTTPS(url: AppConfiguration.httpsCheckURL)
            dnsResult = dns
            httpsResult = https
            isChecking = false
            Haptics.success()
        }
    }

    private func createExport() {
        guard !isExporting else { return }
        isExporting = true
        exportMessage = nil
        defer { isExporting = false }
        guard let payload = buildExportPayload() else {
            exportMessage = "There is no local data to export yet."
            return
        }
        do {
            exportURL = try SecureExportService.writeEncryptedExport(plaintext: payload)
            exportMessage = L10n.text("security.export.ready")
            Haptics.success()
        } catch {
            exportMessage = error.localizedDescription
        }
    }

    private func buildExportPayload() -> Data? {
        var payload: [String: Any] = [
            "generatedAt": ISO8601DateFormatter().string(from: Date()),
            "app": AppConfiguration.appName,
            "version": AppConfiguration.marketingVersion,
            "hasPhoneNumberInKeychain": KeychainHelper.shared.hasPhoneNumber,
            "settings": [
                "appearance": UserDefaults.standard.string(forKey: "appearance") ?? "unknown",
                "language": UserDefaults.standard.string(forKey: "appLanguage") ?? "en",
                "retention": UserDefaults.standard.string(forKey: "dataRetention") ?? "unknown"
            ]
        ]
        if let planData = try? JSONEncoder().encode(PlanStore.shared.profile),
           let planObject = try? JSONSerialization.jsonObject(with: planData) {
            payload["plan"] = planObject
        }
        if let testsData = try? JSONEncoder().encode(TestHistoryStore.shared.results),
           let testsObject = try? JSONSerialization.jsonObject(with: testsData) {
            payload["speedTests"] = testsObject
        }
        if let usageData = try? JSONEncoder().encode(UsageStore.shared.entries),
           let usageObject = try? JSONSerialization.jsonObject(with: usageData) {
            payload["manualUsage"] = usageObject
        }
        payload["networkHistory"] = [
            "connectivitySamples": NetworkHistoryStore.shared.samples.count,
            "diagnosticRecords": NetworkHistoryStore.shared.diagnostics.count
        ]
        return try? JSONSerialization.data(withJSONObject: payload, options: [.prettyPrinted, .sortedKeys])
    }
}
