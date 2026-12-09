import SwiftUI

struct AboutView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("About")
                    .font(LCTypography.largeTitle())
                LCCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(AppConfiguration.appName)
                            .font(LCTypography.title())
                        Text("Version \(AppConfiguration.marketingVersion) (Build \(AppConfiguration.buildNumber))")
                            .foregroundStyle(LCColors.textSecondary)
                    }
                }
                LCCard {
                    VStack(alignment: .leading, spacing: 8) {
                        LCSectionHeader(title: "Disclaimer")
                        Text(AppConfiguration.disclaimer)
                            .font(.body)
                            .foregroundStyle(LCColors.textPrimary)
                    }
                }
                LCCard {
                    VStack(alignment: .leading, spacing: 8) {
                        LCSectionHeader(title: "Source code")
                        Link(AppConfiguration.repositoryURL, destination: URL(string: AppConfiguration.repositoryURL)!)
                            .foregroundStyle(LCColors.cyan)
                    }
                }
                LCCard {
                    VStack(alignment: .leading, spacing: 8) {
                        LCSectionHeader(title: "Privacy")
                        Text("No trackers, no analytics SDKs, no accounts. Your data stays on your device. Speed tests contact only the public Cloudflare speed-test endpoints.")
                            .font(.body)
                            .foregroundStyle(LCColors.textSecondary)
                    }
                }
            }
            .padding()
        }
        .background(LCColors.background)
        .foregroundStyle(LCColors.textPrimary)
        .navigationTitle("About")
    }
}
