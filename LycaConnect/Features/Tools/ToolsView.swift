import SwiftUI

struct ToolsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Smart Tools")
                    .font(LCTypography.largeTitle())
                    .foregroundStyle(LCColors.textPrimary)
                Text("Everything here measures or guides. Nothing is simulated, and anything iOS does not allow is labelled honestly.")
                    .font(.body)
                    .foregroundStyle(LCColors.textSecondary)

                LCSectionHeader(title: "Understand your network")
                LCToolCard(title: "Network Intelligence",
                           subtitle: "Connection history, uptime and diagnostics recorded while the app runs.",
                           systemImage: "waveform.path.ecg") {
                    NetworkIntelligenceView()
                }
                LCToolCard(title: "Connection Advisor",
                           subtitle: "Run measurable connectivity, internet, DNS and HTTPS checks.",
                           systemImage: "stethoscope") {
                    ConnectionAdvisorView()
                }

                LCSectionHeader(title: "Plan & data")
                LCToolCard(title: "Plan Assistant",
                           subtitle: "Your plan details, billing cycles and data accounting.",
                           systemImage: "calendar.badge.clock") {
                    PlanAssistantView()
                }

                LCSectionHeader(title: "Devices & automation")
                LCToolCard(title: "Multi-Device Setup",
                           subtitle: "Guides for Mac, iPad, iPhone and hotspot configuration.",
                           systemImage: "laptopcomputer.and.iphone") {
                    MultiDeviceSetupView()
                }
                LCToolCard(title: "Automation & Shortcuts",
                           subtitle: "App Intents, Siri, Shortcuts and widget guidance.",
                           systemImage: "wand.and.stars") {
                    AutomationCenterView()
                }

                LCSectionHeader(title: "Privacy & security")
                LCToolCard(title: "Security Center",
                           subtitle: "Keychain status, HTTPS/DNS checks, encrypted export and data deletion.",
                           systemImage: "lock.shield.fill") {
                    SecurityCenterView()
                }

                LCSectionHeader(title: "UK free telecom")
                LCToolCard(title: "UK Numbers & SMS Hub",
                           subtitle: "Genuinely free UK +44 SMS routes, classifications and provider handoff.",
                           systemImage: "number.circle") {
                    SmsHubView()
                }
                LCToolCard(title: "Free eSIM Discovery",
                           subtitle: "Genuinely free UK eSIM offers with official activation pages.",
                           systemImage: "sim.card") {
                    EsimDiscoveryView()
                }
                LCToolCard(title: "eSIM Activation",
                           subtitle: "Free eSIM activation workflow through Apple's supported flows.",
                           systemImage: "arrow.triangle.2.circlepath") {
                    EsimActivationView()
                }
                LCToolCard(title: "UK Numbers",
                           subtitle: "Free +44 number routes and activation guidance.",
                           systemImage: "at") {
                    UKNumberCenterView()
                }
                LCToolCard(title: "Connect Number + eSIM",
                           subtitle: "Free UK number plus free eSIM data, or carrier trial.",
                           systemImage: "link") {
                    TelecomConnectView()
                }
                LCToolCard(title: "VIP Number Finder",
                               subtitle: "Research-driven UK +44 VIP number discovery, patterns, free-only and eSIM compatibility.",
                               systemImage: "at") {
                    VIPNumberFinderView()
                }

                LCCard {
                    Text("Lyca Connect cannot control Personal Hotspot, read your Lyca bill, or see devices connected to your hotspot. Tools that rely on those are guides, not measurements.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.textMuted)
                }
            }
            .padding()
        }
        .background(LCColors.background)
        .navigationTitle("Smart Tools")
    }
}
