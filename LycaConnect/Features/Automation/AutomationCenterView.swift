import SwiftUI
import UIKit

struct AutomationCenterView: View {
    @Environment(\.openURL) private var openURL

    private struct IntentInfo: Identifiable {
        let id = UUID()
        let title: String
        let detail: String
        let image: String
    }

    private struct RouteInfo: Identifiable {
        let id = UUID()
        let title: String
        let detail: String
        let route: String
        let image: String
    }

    private let intents: [IntentInfo] = [
        IntentInfo(title: "Run Network Diagnostics",
                   detail: "Checks connectivity, internet, DNS and HTTPS, then speaks a measured recommendation.",
                   image: "waveform.path.ecg"),
        IntentInfo(title: "Display Last Speed Test",
                   detail: "Reads the most recent real measurement stored on this device.",
                   image: "speedometer"),
        IntentInfo(title: "Open Speed Test",
                   detail: "Opens the Lab. You still approve the data size before a test runs.",
                   image: "arrow.up.arrow.down.circle"),
        IntentInfo(title: "Open Hotspot Assistant",
                   detail: "Opens the guided Personal Hotspot steps in the app.",
                   image: "personalhotspot"),
        IntentInfo(title: "Open Network History",
                   detail: "Opens Network Intelligence with recorded connectivity and diagnostics.",
                   image: "clock.arrow.circlepath")
    ]

    private let routes: [RouteInfo] = [
        RouteInfo(title: "Connection Advisor", detail: "lycaconnect://advisor",
                  route: "advisor", image: "stethoscope"),
        RouteInfo(title: "Plan Assistant", detail: "lycaconnect://plan",
                  route: "plan", image: "calendar.badge.clock"),
        RouteInfo(title: "Network Intelligence", detail: "lycaconnect://network-intelligence",
                  route: "network-intelligence", image: "waveform.path.ecg"),
        RouteInfo(title: "Smart Tools", detail: "lycaconnect://tools",
                  route: "tools", image: "square.grid.2x2")
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Automation & Shortcuts")
                    .font(LCTypography.largeTitle())
                    .foregroundStyle(LCColors.textPrimary)
                Text("Lyca Connect integrates with Siri, the Shortcuts app and Home Screen widgets. Network tests still require you to open the app and approve data use.")
                    .font(.body)
                    .foregroundStyle(LCColors.textSecondary)

                intentsCard
                shortcutsCard
                widgetsCard
                deepLinksCard
                limitsCard
            }
            .padding()
        }
        .background(LCColors.background)
        .navigationTitle("Automation & Shortcuts")
    }

    private var intentsCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 12) {
                LCSectionHeader(title: "Built-in App Intents")
                ForEach(intents) { intent in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: intent.image)
                            .foregroundStyle(LCColors.cyan)
                            .frame(width: 26)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(intent.title)
                                .font(.subheadline.bold())
                                .foregroundStyle(LCColors.textPrimary)
                            Text(intent.detail)
                                .font(.footnote)
                                .foregroundStyle(LCColors.textSecondary)
                        }
                    }
                }
            }
        }
    }

    private var shortcutsCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Use with Shortcuts")
                LCStepRow(number: 1, text: "Open the Shortcuts app and create a new shortcut.")
                LCStepRow(number: 2, text: "Search for Lyca Connect and pick an action such as Run Network Diagnostics.")
                LCStepRow(number: 3, text: "Add it to Siri, a Home Screen shortcut or a personal automation.")
                Button {
                    openShortcutsApp()
                } label: {
                    Label("Open Shortcuts App", systemImage: "arrow.up.right.square")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(LCColors.cardElevated)
                        .foregroundStyle(LCColors.textPrimary)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(.top, 4)
            }
        }
    }

    private var widgetsCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Home Screen widgets")
                Text("The Lyca Connect widget shows the last snapshot recorded by the app: connection type and the most recent measured download and upload speeds.")
                    .font(.body)
                    .foregroundStyle(LCColors.textSecondary)
                LCStepRow(number: 1, text: "Touch and hold an empty area of the Home Screen.")
                LCStepRow(number: 2, text: "Tap Edit or the add button, then choose Add Widget.")
                LCStepRow(number: 3, text: "Search for Lyca Connect and add the small or medium widget.")
                Text("Widget refresh timing is controlled by iOS. A widget cannot show live hotspot state or live signal strength, and it updates from the app's last snapshot, not in the background.")
                    .font(.footnote)
                    .foregroundStyle(LCColors.textMuted)
            }
        }
    }

    private var deepLinksCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 10) {
                LCSectionHeader(title: "Deep links")
                Text("These links open a tool directly, from Shortcuts, a widget or another app.")
                    .font(.footnote)
                    .foregroundStyle(LCColors.textSecondary)
                ForEach(routes) { route in
                    Button {
                        if let url = URL(string: "lycaconnect://\(route.route)") {
                            openURL(url)
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: route.image)
                                .foregroundStyle(LCColors.cyan)
                                .frame(width: 24)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(route.title)
                                    .font(.subheadline.bold())
                                    .foregroundStyle(LCColors.textPrimary)
                                Text(route.detail)
                                    .font(.caption.monospaced())
                                    .foregroundStyle(LCColors.textMuted)
                            }
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption.bold())
                                .foregroundStyle(LCColors.textMuted)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var limitsCard: some View {
        LCCard {
            VStack(alignment: .leading, spacing: 8) {
                LCSectionHeader(title: "Background limits")
                LCBulletRow(text: "iOS does not allow background speed tests or continuous network monitoring. History is recorded only while the app is running.")
                LCBulletRow(text: "Shortcuts can open Lyca Connect and run diagnostics, but data-using speed tests always ask for approval.")
                LCBulletRow(text: "Automation cannot switch Personal Hotspot on or off; iOS reserves that control for the Settings app.")
            }
        }
    }

    private func openShortcutsApp() {
        if let url = URL(string: "shortcuts://"), UIApplication.shared.canOpenURL(url) {
            openURL(url)
        }
    }
}
