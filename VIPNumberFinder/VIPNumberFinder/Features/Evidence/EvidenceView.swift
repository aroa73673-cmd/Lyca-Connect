import SwiftUI

struct EvidenceView: View {
    @State private var checks: [SourceCheck] = []
    @State private var isChecking = false

    private let http = HTTPClient(session: HTTPClient.makeSession())

    var body: some View {
        ZStack {
            VNFBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    methodology
                    liveProviders
                    linkChecks
                    notClaimed
                }
                .padding(16)
                .padding(.bottom, 24)
            }
        }
        .navigationTitle("Evidence & sources")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(VNFTheme.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }

    private var methodology: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 8) {
                VNFSectionHeader(title: "Live-data methodology",
                                 subtitle: "Registered \(ProviderRegistry.verifiedOn)")
                bullet("Search-time queries only: every offer is fetched live from a provider's public inventory.")
                bullet("No bundled inventory: deleting the cache cannot conjure a number; the app has no sample offers.")
                bullet("Errors are shown, not hidden: a failed source is reported instead of replaced with stale data.")
                bullet("Provider claims are labelled: eSIM and portability text is attributed to the provider.")
                bullet("No payments and no accounts: checkout always happens on the provider's own website.")
            }
        }
    }

    private var liveProviders: some View {
        VStack(alignment: .leading, spacing: 10) {
            VNFSectionHeader(title: "Provider register")
            ForEach(ProviderRegistry.records) { provider in
                VNFCard {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(provider.name)
                                .font(VNFTheme.heading(16))
                                .foregroundStyle(VNFTheme.textPrimary)
                            Spacer()
                            VNFBadge(text: provider.liveInApp ? "Live in app" : "Guidance only",
                                     tone: provider.liveInApp ? .live : .neutral)
                        }
                        Text(provider.tagline)
                            .font(VNFTheme.body(12))
                            .foregroundStyle(VNFTheme.textSecondary)
                        Divider().overlay(Color.white.opacity(0.08))
                        labelled("Network", provider.networkNote)
                        labelled("eSIM", provider.esimNote)
                        labelled("Portability", provider.portingNote)
                        labelled("Evidence", provider.evidenceNote)
                        HStack(spacing: 12) {
                            Link("Provider site", destination: provider.website)
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundStyle(VNFTheme.cyan)
                            if let inventory = provider.inventoryURL {
                                Link("Inventory", destination: inventory)
                                    .font(.system(size: 12, weight: .bold, design: .rounded))
                                    .foregroundStyle(VNFTheme.cyan)
                            }
                            Spacer()
                            Text("Verified \(provider.verifiedOn)")
                                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                .foregroundStyle(VNFTheme.textMuted)
                        }
                    }
                }
            }
        }
    }

    private var linkChecks: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    VNFSectionHeader(title: "Official-link checks")
                    Spacer()
                    Button {
                        Task { await runChecks() }
                    } label: {
                        Text(isChecking ? "Checking…" : "Run checks")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundStyle(VNFTheme.cyan)
                    }
                    .disabled(isChecking)
                }
                Text("Optional reachability probe of official pages. Automated checks may be blocked by bot protection; that is reported, not treated as a failure of the provider.")
                    .font(VNFTheme.body(11))
                    .foregroundStyle(VNFTheme.textMuted)
                if checks.isEmpty {
                    Text("No checks run in this session.")
                        .font(VNFTheme.body(12))
                        .foregroundStyle(VNFTheme.textSecondary)
                } else {
                    ForEach(checks) { check in
                        VStack(alignment: .leading, spacing: 3) {
                            HStack(spacing: 6) {
                                VNFStatusDot(color: check.reachable ? VNFTheme.green : VNFTheme.gold)
                                Text(shortHost(check.url))
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                                    .foregroundStyle(VNFTheme.textPrimary)
                                Spacer()
                                Text(check.checkedAt.formatted(date: .omitted, time: .shortened))
                                    .font(.system(size: 10, design: .monospaced))
                                    .foregroundStyle(VNFTheme.textMuted)
                            }
                            Text(check.message)
                                .font(.system(size: 11))
                                .foregroundStyle(VNFTheme.textSecondary)
                            Link(check.url.absoluteString, destination: check.url)
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundStyle(VNFTheme.cyan)
                                .lineLimit(1)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
    }

    private var notClaimed: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("What this app does not claim")
                    .font(VNFTheme.heading(16))
                    .foregroundStyle(VNFTheme.textPrimary)
                bullet("It does not test SMS, voice or portability on any number.")
                bullet("It does not guarantee stock, price, delivery or activation timelines.")
                bullet("It does not represent any provider or take a commission.")
                bullet("It does not install eSIMs or transfer numbers; Lyca and the selling provider do that.")
            }
        }
    }

    private func bullet(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Circle().fill(VNFTheme.cyan).frame(width: 5, height: 5).padding(.top, 6)
            Text(text).font(VNFTheme.body(12)).foregroundStyle(VNFTheme.textSecondary)
        }
    }

    private func labelled(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 10, weight: .heavy, design: .rounded))
                .foregroundStyle(VNFTheme.gold)
            Text(text)
                .font(VNFTheme.body(12))
                .foregroundStyle(VNFTheme.textSecondary)
        }
    }

    private func shortHost(_ url: URL) -> String {
        url.host?.replacingOccurrences(of: "www.", with: "") ?? url.absoluteString
    }

    private func runChecks() async {
        isChecking = true
        let urls = [
            URL(string: "https://numbersmarket.co.uk")!,
            URL(string: "https://goldnumbers4you.co.uk")!,
            URL(string: "https://www.1pmobile.com/gold-numbers")!,
            SupportLinks.ofcomSwitching,
            SupportLinks.lycaPortInGuide,
            SupportLinks.lycaESIM
        ]
        checks = await withTaskGroup(of: SourceCheck.self, returning: [SourceCheck].self) { group in
            for url in urls {
                group.addTask { await http.checkReachability(of: url) }
            }
            var results: [SourceCheck] = []
            for await result in group { results.append(result) }
            return results.sorted { $0.url.absoluteString < $1.url.absoluteString }
        }
        isChecking = false
    }
}
