import SwiftUI

struct SettingsView: View {
    @Environment(\.openURL) private var openURL

    private var version: String {
        let v = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        let b = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
        return "\(v) (\(b))"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                VNFBackground()
                ScrollView {
                    VStack(spacing: 14) {
                        aboutCard
                        researchCard
                        officialLinksCard
                        companionCard
                        disclaimerCard
                        Text("VIP Number Finder · version \(version)")
                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                            .foregroundStyle(VNFTheme.textMuted)
                            .padding(.top, 4)
                    }
                    .padding(16)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("More")
            .toolbarBackground(VNFTheme.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }

    private var aboutCard: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(VNFTheme.gold)
                    Text("VIP Number Finder")
                        .font(VNFTheme.heading(18))
                        .foregroundStyle(VNFTheme.textPrimary)
                }
                Text("A UK VIP-number finder that searches official provider inventories live. Built to be honest about what is verified and what only the provider can confirm.")
                    .font(VNFTheme.body(13))
                    .foregroundStyle(VNFTheme.textSecondary)
                HStack(spacing: 6) {
                    VNFBadge(text: "iPhone", tone: .source, systemImage: "iphone")
                    VNFBadge(text: "iOS 17+", tone: .neutral)
                    VNFBadge(text: "No accounts", tone: .neutral)
                }
            }
        }
    }

    private var researchCard: some View {
        NavigationLink {
            EvidenceView()
        } label: {
            VNFCard {
                HStack {
                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(VNFTheme.cyan)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Evidence & sources")
                            .font(VNFTheme.heading(16))
                            .foregroundStyle(VNFTheme.textPrimary)
                        Text("Provider register, live-data methodology, official-link checks.")
                            .font(VNFTheme.body(12))
                            .foregroundStyle(VNFTheme.textSecondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(VNFTheme.textMuted)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var officialLinksCard: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("Official guidance")
                    .font(VNFTheme.heading(16))
                    .foregroundStyle(VNFTheme.textPrimary)
                Link("Ofcom: switching mobile provider", destination: SupportLinks.ofcomSwitching)
                Link("Lyca: transfer your number", destination: SupportLinks.lycaPortInGuide)
                Link("Lyca: port-in form", destination: SupportLinks.lycaPortInForm)
                Link("Lyca: eSIM", destination: SupportLinks.lycaESIM)
                Link("Lyca: eSIM activation", destination: SupportLinks.lycaESIMActivation)
            }
            .font(.system(size: 13, weight: .bold, design: .rounded))
            .foregroundStyle(VNFTheme.cyan)
        }
    }

    private var companionCard: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Companion app")
                    .font(VNFTheme.heading(16))
                    .foregroundStyle(VNFTheme.textPrimary)
                Text("If Lyca Connect is installed on this iPhone, you can jump straight to it after choosing a number.")
                    .font(VNFTheme.body(12))
                    .foregroundStyle(VNFTheme.textSecondary)
                Button {
                    openURL(SupportLinks.lycaConnectScheme)
                } label: {
                    Label("Open Lyca Connect (if installed)", systemImage: "arrow.up.forward.app")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(VNFTheme.gold)
                }
            }
        }
    }

    private var disclaimerCard: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Important")
                    .font(VNFTheme.heading(16))
                    .foregroundStyle(VNFTheme.red)
                Text("VIP Number Finder is an independent research and discovery tool. It is not affiliated with, endorsed by or partnered with NumbersMarket, GoldNumbers4You, 1pMobile, Lyca Mobile or Ofcom. Prices, availability, eSIM support and portability are set by the providers and can change at any time. Always confirm on the provider's official page before paying.")
                    .font(VNFTheme.body(12))
                    .foregroundStyle(VNFTheme.textSecondary)
            }
        }
    }
}
