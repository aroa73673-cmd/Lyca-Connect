import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var appState: AppState
    @AppStorage("appearance") private var appearanceRaw: String = AppearanceOption.dark.rawValue
    @State private var showingResetConfirmation = false
    @State private var notificationStatusMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Appearance") {
                    Picker("Appearance", selection: $appearanceRaw) {
                        ForEach(AppearanceOption.allCases) { option in
                            Text(option.rawValue).tag(option.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityLabel("Appearance")
                }

                Section("Language") {
                    HStack {
                        Text("English")
                        Spacer()
                        Text("Current").foregroundStyle(LCColors.textSecondary)
                    }
                    HStack {
                        Text("Kurdish")
                        Spacer()
                        Text("Coming soon").foregroundStyle(LCColors.textSecondary)
                    }
                }

                Section("Preferences") {
                    Toggle("Haptics", isOn: $appState.hapticsEnabled)
                    Toggle("Notifications", isOn: $appState.notificationsEnabled)
                        .onChange(of: appState.notificationsEnabled) { _, enabled in
                            Task { await applyNotificationSetting(enabled) }
                        }
                    if let message = notificationStatusMessage {
                        Text(message)
                            .font(.footnote)
                            .foregroundStyle(LCColors.textSecondary)
                    }
                }

                Section("Data") {
                    Picker("Data retention", selection: $appState.retention) {
                        ForEach(DataRetentionOption.allCases) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }
                    .onChange(of: appState.retention) { _, retention in
                        TestHistoryStore.shared.prune(retentionDays: retention.days)
                        UsageStore.shared.prune(retentionDays: retention.days)
                    }
                    NavigationLink("Diagnostics Export") {
                        diagnosticsExportView
                    }
                }

                Section("App") {
                    NavigationLink("SIM Profile") { SIMProfileView() }
                    NavigationLink("Security Center") { SecurityCenterView() }
                    NavigationLink("Help & Support") { HelpView() }
                    NavigationLink("About") { AboutView() }
                        .accessibilityIdentifier("settings.about")
                }

                Section {
                    Button("Reset Settings", role: .destructive) {
                        showingResetConfirmation = true
                    }
                }
            }
            .navigationTitle("More")
            .scrollContentBackground(.hidden)
            .background(LCColors.background)
            .confirmationDialog("Reset settings to defaults?", isPresented: $showingResetConfirmation, titleVisibility: .visible) {
                Button("Reset", role: .destructive) { resetSettings() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Appearance returns to Dark, haptics turn on, notifications turn off, and retention returns to 90 days. Your test history and profile are kept.")
            }
        }
    }

    private var diagnosticsExportView: some View {
        let summary = DiagnosticsSummary.make()
        return ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Diagnostics Export")
                    .font(LCTypography.title())
                Text("A JSON summary of local app state: test count, measured bytes, manual entries and settings. No personal data beyond what you entered.")
                    .font(.body)
                    .foregroundStyle(LCColors.textSecondary)
                Text(summary)
                    .font(.system(.footnote, design: .monospaced))
                    .padding()
                    .background(LCColors.card)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                ShareLink(item: summary, preview: SharePreview("Lyca Connect diagnostics")) {
                    Label("Share Diagnostics (JSON)", systemImage: "square.and.arrow.up")
                }
                .foregroundStyle(LCColors.cyan)
            }
            .padding()
        }
        .background(LCColors.background)
        .foregroundStyle(LCColors.textPrimary)
    }

    private func applyNotificationSetting(_ enabled: Bool) async {
        if enabled {
            let granted = await NotificationManager.shared.requestAuthorization()
            if granted {
                await NotificationManager.shared.scheduleWeeklySummary()
                notificationStatusMessage = "Weekly summary notification scheduled (Mondays, 9:00)."
            } else {
                appState.notificationsEnabled = false
                notificationStatusMessage = "Notification permission was not granted."
            }
        } else {
            await NotificationManager.shared.cancelWeeklySummary()
            notificationStatusMessage = "Weekly summary notification cancelled."
        }
    }

    private func resetSettings() {
        appearanceRaw = AppearanceOption.dark.rawValue
        appState.hapticsEnabled = true
        appState.notificationsEnabled = false
        appState.retention = .days90
        Task { await NotificationManager.shared.cancelWeeklySummary() }
    }
}

private enum DiagnosticsSummary {
    @MainActor
    static func make() -> String {
        let dict: [String: Any] = [
            "app": AppConfiguration.appName,
            "version": AppConfiguration.marketingVersion,
            "build": AppConfiguration.buildNumber,
            "testCount": TestHistoryStore.shared.results.count,
            "totalMeasuredBytes": TestHistoryStore.shared.totalMeasuredBytes,
            "manualEntryCount": UsageStore.shared.entries.count,
            "hasPhoneNumberInKeychain": KeychainHelper.shared.hasPhoneNumber,
            "retention": UserDefaults.standard.string(forKey: "dataRetention") ?? "unknown"
        ]
        guard let data = try? JSONSerialization.data(withJSONObject: dict, options: [.prettyPrinted, .sortedKeys]),
              let text = String(data: data, encoding: .utf8) else {
            return "{}"
        }
        return text
    }
}
