import SwiftUI

struct SettingsView: View {
    @Environment(\.openURL) private var openURL
    @EnvironmentObject private var savedStore: SavedNumberStore
    private let lyca = LycaHandoffCoordinator()

    private var version: String {
        let short = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
        return "\(short) (\(build))"
    }

    private var lycaGuide: Guide? {
        GuideCatalog.all.first { $0.id == "lyca-porting" }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    identityCard
                    policyCard
                    navigationCard
                    statesCard
                    handoffCard
                    disclaimerCard
                }
                .padding(16)
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }
            .background(VNFBackground())
            .navigationTitle("More")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var identityCard: some View {
        VNFCard {
            HStack(spacing: 14) {
                Image(systemName: "sparkles")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(VNFTheme.gold)
                VStack(alignment: .leading, spacing: 3) {
                    Text("VIP Number Finder")
                        .font(VNFTheme.heading(19))
                        .foregroundStyle(VNFTheme.textPrimary)
                    Text("Zero-cost discovery, evidence first")
                        .font(VNFTheme.body(12))
                        .foregroundStyle(VNFTheme.textSecondary)
                    Text("Version \(version)")
                        .font(VNFTheme.body(11))
                        .foregroundStyle(VNFTheme.textMuted)
                }
                Spacer()
            }
        }
    }

    private var policyCard: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Zero-cost policy")
                    .font(VNFTheme.heading(17))
                    .foregroundStyle(VNFTheme.textPrimary)
                Text("No paid listings, no affiliate inventory and no monetary offers exist in this app. A number is listed only when activation and keeping it pass every zero-cost check.")
                    .font(VNFTheme.body(13))
                    .foregroundStyle(VNFTheme.textSecondary)
                HStack(spacing: 8) {
                    VNFBadge(text: "No paid inventory", tone: .live, systemImage: "nosign")
                    VNFBadge(text: "\(savedStore.saved.count) saved", tone: .source, systemImage: "bookmark")
                }
            }
        }
    }

    private var navigationCard: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Explore")
                    .font(VNFTheme.heading(17))
                    .foregroundStyle(VNFTheme.textPrimary)
                NavigationLink {
                    EvidenceView()
                } label: {
                    settingsRow(icon: "doc.text.magnifyingglass", title: "Provider evidence register", detail: "Every state and official source")
                }
                .buttonStyle(.plain)
                if let lycaGuide {
                    NavigationLink(value: lycaGuide) {
                        settingsRow(icon: "arrow.triangle.2.circlepath", title: "Lyca Connect handoff guide", detail: "PAC steps and replacement warning")
                    }
                    .buttonStyle(.plain)
                }
            }
            .navigationDestination(for: Guide.self) { guide in
                GuideDetailView(guide: guide)
            }
        }
    }

    private var statesCard: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("Verification states")
                    .font(VNFTheme.heading(17))
                    .foregroundStyle(VNFTheme.textPrimary)
                ForEach(VerificationStatus.allCases) { status in
                    VStack(alignment: .leading, spacing: 3) {
                        VNFStatusBadge(status: status)
                        Text(status.explanation)
                            .font(VNFTheme.body(11))
                            .foregroundStyle(VNFTheme.textSecondary)
                    }
                }
                Text("Only Verified Free can enter Search results.")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(VNFTheme.green)
                    .padding(.top, 2)
            }
        }
    }

    private var handoffCard: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Lyca Connect")
                    .font(VNFTheme.heading(17))
                    .foregroundStyle(VNFTheme.textPrimary)
                Text("This app opens Lyca Connect through its declared URL scheme. It does not submit a port, activate an eSIM or take payment.")
                    .font(VNFTheme.body(12))
                    .foregroundStyle(VNFTheme.textSecondary)
                Text(lyca.portingWarning)
                    .font(VNFTheme.body(12))
                    .foregroundStyle(VNFTheme.gold)
                VNFSecondaryButton(title: "Open Lyca Connect", systemImage: "arrow.up.right.square") {
                    openURL(LycaHandoffCoordinator.schemeURL)
                }
            }
        }
    }

    private var disclaimerCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Independent research")
                .font(VNFTheme.heading(15))
                .foregroundStyle(VNFTheme.textPrimary)
            Text("VIP Number Finder is not affiliated with any network or with Lyca Mobile. Provider terms can change; always confirm the current terms on the official page before relying on a number.")
                .font(VNFTheme.body(12))
                .foregroundStyle(VNFTheme.textSecondary)
            HStack(spacing: 14) {
                Link("Ofcom", destination: LycaHandoffCoordinator.officialSwitchingURL)
                Link("Lyca Mobile", destination: URL(string: "https://www.lycamobile.co.uk/")!)
            }
            .font(.system(size: 12, weight: .semibold, design: .rounded))
            .foregroundStyle(VNFTheme.cyan)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 4)
    }

    private func settingsRow(icon: String, title: String, detail: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(VNFTheme.cyan)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(VNFTheme.textPrimary)
                Text(detail)
                    .font(VNFTheme.body(11))
                    .foregroundStyle(VNFTheme.textMuted)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(VNFTheme.textMuted)
        }
        .contentShape(Rectangle())
    }
}
