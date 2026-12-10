import SwiftUI

struct NumberDetailView: View {
    let offer: ZeroCostOffer

    @EnvironmentObject private var savedStore: SavedNumberStore
    @Environment(\.openURL) private var openURL
    @State private var saveMessage: String?

    private let lyca = LycaHandoffCoordinator()

    private var checks: [(String, Bool)] {
        [
            ("Total cost is zero", offer.totalCostIsZero),
            ("No top-up or paid plan is required", !offer.requiresTopUpOrPlan),
            ("No card details are required", !offer.requiresCardDetails),
            ("Permanent offer, not a trial", !offer.trialOnly),
            ("Not a public or shared number", !offer.publicOrSharedNumber),
            ("Not VoIP, recycled or temporary", !offer.voipOrTemporary)
        ]
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                numberCard
                checksCard
                evidenceCard
                lycaCard
            }
            .padding(16)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .background(VNFBackground())
        .navigationTitle("Verified number")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Saved numbers", isPresented: Binding(
            get: { saveMessage != nil },
            set: { if !$0 { saveMessage = nil } }
        )) {
            Button("OK") { saveMessage = nil }
        } message: {
            Text(saveMessage ?? "")
        }
    }

    private var numberCard: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VNFStatusBadge(status: offer.status)
                    Spacer()
                    Button {
                        let saved = savedStore.toggle(offer)
                        saveMessage = saved
                            ? (savedStore.isSaved(offer) ? "This number is saved." : "This number was removed from Saved.")
                            : "This number no longer passes the current zero-cost checks, so it cannot be saved."
                    } label: {
                        Label(savedStore.isSaved(offer) ? "Saved" : "Save", systemImage: savedStore.isSaved(offer) ? "bookmark.fill" : "bookmark")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(savedStore.isSaved(offer) ? VNFTheme.gold : VNFTheme.textPrimary)
                    }
                    .buttonStyle(.plain)
                }

                Text(offer.displayNumber ?? "Verified number")
                    .font(VNFTheme.mono(28))
                    .foregroundStyle(VNFTheme.textPrimary)

                Text("\(offer.provider) • \(offer.network)")
                    .font(VNFTheme.body(14))
                    .foregroundStyle(VNFTheme.textSecondary)

                Text("Verified \(offer.verifiedAt.formatted(date: .long, time: .omitted))")
                    .font(VNFTheme.body(12))
                    .foregroundStyle(VNFTheme.textMuted)
            }
        }
    }

    private var checksCard: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("Zero-cost gate")
                    .font(VNFTheme.heading(17))
                    .foregroundStyle(VNFTheme.textPrimary)
                ForEach(checks.indices, id: \.self) { index in
                    VNFCheckRow(passed: checks[index].1, text: checks[index].0)
                }
                Text("This offer entered the results list only after the eligibility engine passed every check above.")
                    .font(VNFTheme.body(12))
                    .foregroundStyle(VNFTheme.textMuted)
                    .padding(.top, 2)
            }
        }
    }

    private var evidenceCard: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("Official evidence")
                    .font(VNFTheme.heading(17))
                    .foregroundStyle(VNFTheme.textPrimary)
                Text(offer.notes)
                    .font(VNFTheme.body(13))
                    .foregroundStyle(VNFTheme.textSecondary)
                ForEach(offer.evidenceURLs, id: \.absoluteString) { url in
                    Link(destination: url) {
                        HStack(spacing: 8) {
                            Image(systemName: "link")
                            Text(url.host ?? "Official source")
                                .lineLimit(1)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                        }
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(VNFTheme.cyan)
                    }
                }
                Text("Evidence is checked against official provider pages and must stay within the 30-day freshness window.")
                    .font(VNFTheme.body(11))
                    .foregroundStyle(VNFTheme.textMuted)
            }
        }
    }

    private var lycaCard: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("Keep this number with Lyca Connect")
                    .font(VNFTheme.heading(17))
                    .foregroundStyle(VNFTheme.textPrimary)
                Text(lyca.portingWarning)
                    .font(VNFTheme.body(13))
                    .foregroundStyle(VNFTheme.gold)
                Text(lyca.pacInstruction)
                    .font(VNFTheme.body(13))
                    .foregroundStyle(VNFTheme.textSecondary)
                Button {
                    openURL(LycaHandoffCoordinator.schemeURL)
                } label: {
                    Label("Open Lyca Connect", systemImage: "arrow.up.right.square")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .foregroundStyle(Color(hex: 0x04121F))
                        .background(VNFTheme.brandGradient)
                        .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                }
                .buttonStyle(.plain)
                Text("If the app does not open, install Lyca Connect first, then use the official Lyca porting guidance. This app never submits a port or activates an eSIM automatically.")
                    .font(VNFTheme.body(11))
                    .foregroundStyle(VNFTheme.textMuted)
            }
        }
    }
}
