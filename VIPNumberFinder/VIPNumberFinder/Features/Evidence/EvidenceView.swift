import SwiftUI

enum EvidenceFilter: String, CaseIterable, Identifiable, Hashable {
    case all
    case verifiedFree
    case conditional
    case unverified
    case expired
    case rejected

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "All states"
        case .verifiedFree: return "Verified Free"
        case .conditional: return "Conditional"
        case .unverified: return "Unverified"
        case .expired: return "Expired"
        case .rejected: return "Rejected"
        }
    }

    var status: VerificationStatus? {
        switch self {
        case .all: return nil
        case .verifiedFree: return .verifiedFree
        case .conditional: return .conditional
        case .unverified: return .unverified
        case .expired: return .expired
        case .rejected: return .rejected
        }
    }
}

struct EvidenceView: View {
    @EnvironmentObject private var repository: NumberOfferRepository
    @State private var filter: EvidenceFilter = .all

    private var filtered: [ProviderEvidence] {
        guard let status = filter.status else { return repository.evidence }
        return repository.evidence.filter { $0.status == status }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                summaryCard
                filterRow
                if filtered.isEmpty {
                    VNFCard {
                        VNFEmptyState(
                            systemImage: "doc.text.magnifyingglass",
                            title: "No evidence in this state",
                            message: "Try another status filter. Only Verified Free can enter search results; every other state remains here for audit."
                        )
                    }
                } else {
                    ForEach(filtered) { evidence in
                        evidenceCard(evidence)
                    }
                }
                policyCard
            }
            .padding(16)
            .frame(maxWidth: 900)
            .frame(maxWidth: .infinity)
        }
        .background(VNFBackground())
        .navigationTitle("Provider evidence")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if !repository.hasLoaded {
                await repository.refresh()
            }
        }
    }

    private var summaryCard: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("Zero-cost evidence register")
                    .font(VNFTheme.heading(18))
                    .foregroundStyle(VNFTheme.textPrimary)
                Text("Official provider terms are checked against zero-cost criteria. Rejected evidence stays visible so the decision can be audited.")
                    .font(VNFTheme.body(13))
                    .foregroundStyle(VNFTheme.textSecondary)
                HStack(spacing: 8) {
                    VNFBadge(text: "\(repository.providerCount) providers", tone: .source, systemImage: "building.2")
                    VNFBadge(text: "\(repository.rejectedCount) rejected", tone: .danger, systemImage: "xmark.octagon")
                    VNFBadge(text: "\(repository.conditionalCount) conditional", tone: .warn, systemImage: "questionmark.circle")
                }
                if let lastUpdated = repository.lastUpdated {
                    Text("Register refreshed \(lastUpdated.formatted(date: .abbreviated, time: .shortened))")
                        .font(VNFTheme.body(11))
                        .foregroundStyle(VNFTheme.textMuted)
                }
            }
        }
    }

    private var filterRow: some View {
        Picker("Evidence state", selection: $filter) {
            ForEach(EvidenceFilter.allCases) { item in
                Text(item.title).tag(item)
            }
        }
        .pickerStyle(.menu)
        .tint(VNFTheme.cyan)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityIdentifier("evidenceFilter")
    }

    private func evidenceCard(_ evidence: ProviderEvidence) -> some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(evidence.provider)
                            .font(VNFTheme.heading(17))
                            .foregroundStyle(VNFTheme.textPrimary)
                        Text(evidence.network)
                            .font(VNFTheme.body(12))
                            .foregroundStyle(VNFTheme.textSecondary)
                    }
                    Spacer()
                    VNFStatusBadge(status: evidence.status)
                }

                Text(evidence.offerSummary)
                    .font(VNFTheme.body(13))
                    .foregroundStyle(VNFTheme.textPrimary)

                Text(evidence.decisionReason)
                    .font(VNFTheme.body(12))
                    .foregroundStyle(VNFTheme.textSecondary)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Official evidence note")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundStyle(VNFTheme.textMuted)
                        .textCase(.uppercase)
                    Text(evidence.evidenceQuote)
                        .font(.system(size: 12, weight: .regular, design: .serif))
                        .foregroundStyle(VNFTheme.textSecondary)
                        .italic()
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white.opacity(0.04))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                flagBadges(evidence)

                ForEach(evidence.officialURLs, id: \.absoluteString) { url in
                    Link(destination: url) {
                        HStack(spacing: 6) {
                            Image(systemName: "link")
                            Text(url.host ?? "Official source").lineLimit(1)
                            Image(systemName: "arrow.up.right")
                        }
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(VNFTheme.cyan)
                    }
                }

                Text("Checked \(evidence.checkedOn.formatted(date: .long, time: .omitted))")
                    .font(VNFTheme.body(10))
                    .foregroundStyle(VNFTheme.textMuted)
            }
        }
    }

    @ViewBuilder
    private func flagBadges(_ evidence: ProviderEvidence) -> some View {
        let flags: [(String, Bool, VNFBadgeTone)] = [
            ("Top-up or plan required", evidence.requiresTopUpOrPlan, .danger),
            ("Card details required", evidence.requiresCardDetails, .danger),
            ("Trial only", evidence.trialOnly, .danger),
            ("Eligibility restricted", evidence.eligibilityRestricted, .warn),
            ("Public or shared", evidence.publicOrSharedNumber, .danger),
            ("VoIP or temporary", evidence.voipOrTemporary, .danger)
        ]
        let active = flags.filter { $0.1 }
        if active.isEmpty {
            VNFBadge(text: "No exclusion flags", tone: .live, systemImage: "checkmark.circle")
        } else {
            VStack(alignment: .leading, spacing: 6) {
                ForEach(active.indices, id: \.self) { index in
                    VNFBadge(text: active[index].0, tone: active[index].2, systemImage: "exclamationmark.circle")
                }
            }
        }
    }

    private var policyCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Evidence policy")
                .font(VNFTheme.heading(15))
                .foregroundStyle(VNFTheme.textPrimary)
            Text("Summaries come from official provider terms and help pages. Reachability of a page is not proof that a particular number is available. Positive evidence expires after 30 days without a re-check.")
                .font(VNFTheme.body(12))
                .foregroundStyle(VNFTheme.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 4)
    }
}
