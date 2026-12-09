import SwiftUI

struct SecurityCenterView: View {
    @EnvironmentObject private var appState: AppState
    @State private var showingDeleteConfirmation = false
    @State private var deletedMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Security Center")
                        .font(LCTypography.largeTitle())
                        .foregroundStyle(LCColors.textPrimary)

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
                            Text("Your optional phone number is kept in the iOS Keychain (device-only, unlocked with your device). It is never stored in UserDefaults and never sent anywhere.")
                                .font(.footnote)
                                .foregroundStyle(LCColors.textSecondary)
                        }
                    }

                    LCCard {
                        VStack(alignment: .leading, spacing: 8) {
                            LCSectionHeader(title: "No trackers")
                            Text("Lyca Connect contains no trackers, no analytics SDKs and no third-party dependencies. Nothing about how you use the app is collected or sent anywhere.")
                                .font(.body)
                                .foregroundStyle(LCColors.textSecondary)
                        }
                    }

                    LCCard {
                        VStack(alignment: .leading, spacing: 8) {
                            LCSectionHeader(title: "Permissions")
                            Text("This app requests no special permissions. It does not ask for your location, contacts, photos or microphone. Notifications are optional — enabling them only schedules a weekly local summary on your device.")
                                .font(.body)
                                .foregroundStyle(LCColors.textSecondary)
                        }
                    }

                    LCCard {
                        VStack(alignment: .leading, spacing: 8) {
                            LCSectionHeader(title: "Network")
                            Text("All network traffic from this app is HTTPS only, and only to the speed-test and check endpoints (speed.cloudflare.com, www.cloudflare.com, 1.1.1.1). No other network calls are made.")
                                .font(.body)
                                .foregroundStyle(LCColors.textSecondary)
                        }
                    }

                    LCCard {
                        VStack(alignment: .leading, spacing: 8) {
                            LCSectionHeader(title: "Delete all app data")
                            Text("Removes your test history, manual usage entries, SIM profile, stored phone number and all app settings from this device.")
                                .font(.body)
                                .foregroundStyle(LCColors.textSecondary)
                            LCButton(title: "Delete All App Data", style: .destructive) {
                                showingDeleteConfirmation = true
                            }
                            if let message = deletedMessage {
                                Text(message)
                                    .font(.footnote)
                                    .foregroundStyle(LCColors.success)
                            }
                        }
                    }
                }
                .padding()
            }
            .background(LCColors.background)
            .confirmationDialog("Delete all app data?", isPresented: $showingDeleteConfirmation, titleVisibility: .visible) {
                Button("Delete Everything", role: .destructive) {
                    appState.deleteAllAppData()
                    deletedMessage = "All app data deleted."
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This cannot be undone.")
            }
        }
    }
}
