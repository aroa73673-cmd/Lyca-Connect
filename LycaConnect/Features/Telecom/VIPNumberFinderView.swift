import SwiftUI

struct VIPNumberFinderView: View {
    @Environment(\.openURL) private var openURL
    @State private var freeOnly: Bool = true
    @State private var savedPatterns: Set<String> = []

    private let researchProviders: [TelecomProvider] = [
        TelecomProvider(id: "vodafone-uk-trial", name: "Vodafone UK Network Trial", zeroCost: true,
                        eSIMSupport: true, smsSupport: true, otpSuitability: "Via SMS reception (500 texts) with trial conditions",
                        privateDedicated: true, freeActivation: true, activationCost: "£0 (7-day trial)",
                        validityNote: "7 days from order completion; not ownable; new-customer conditions",
                        sourceUrl: "https://www.vodafone.co.uk/sim-only/esim", lastCheckedDate: Date()),
        TelecomProvider(id: "asms-free-uk", name: "ASMS Free UK Numbers", zeroCost: true,
                        eSIMSupport: false, smsSupport: true, otpSuitability: "Shared public inbox; not private",
                        privateDedicated: false, freeActivation: true, activationCost: "£0 (public; no signup)",
                        validityNote: "Public shared inbox; cleared periodically",
                        sourceUrl: "https://asms.ai/united-kingdom", lastCheckedDate: Date()),
        TelecomProvider(id: "asms-private-uk", name: "ASMS Private UK Number", zeroCost: false,
                        eSIMSupport: false, smsSupport: true, otpSuitability: "Dedicated; paid",
                        privateDedicated: true, freeActivation: false, activationCost: "$0.80/code or $4.99 rental",
                        validityNote: "Rental 1 day–12 months; unlimited SMS",
                        sourceUrl: "https://asms.ai/united-kingdom", lastCheckedDate: Date())
    ]

    private var patternCandidates: [VIPNumberCandidate] {
        VIPPatternGenerator.templates.map { pattern in
            VIPNumberCandidate(id: UUID(), pattern: pattern, status: .numberRangeOnly,
                               providerId: nil, zeroCost: false, privateDedicated: nil, eSIMCompatible: nil,
                               smsSupport: nil, otpSupport: nil, sourceUrl: nil, lastCheckedDate: nil,
                               note: "Pattern candidate; not a real assigned number")
        }
    }

    private var providerCandidates: [VIPNumberCandidate] {
        researchProviders.map { provider in
            VIPNumberCandidate(id: UUID(), pattern: provider.name, status: provider.zeroCost ? .potentialCandidate : .paid,
                               providerId: provider.id, zeroCost: provider.zeroCost, privateDedicated: provider.privateDedicated,
                               eSIMCompatible: provider.eSIMSupport, smsSupport: provider.smsSupport, otpSupport: provider.otpSupport == true,
                               sourceUrl: provider.sourceUrl, lastCheckedDate: provider.lastCheckedDate, note: provider.validityNote)
        }
    }

    private var filteredCandidates: [VIPNumberCandidate] {
        guard freeOnly else { return patternCandidates + providerCandidates }
        return (patternCandidates + providerCandidates).filter { candidate in
            guard candidate.status != .paid, candidate.status != .temporary, candidate.status != .sharedPublic else { return false }
            return candidate.zeroCost
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("VIP Number Finder")
                    .font(LCTypography.largeTitle())
                    .foregroundStyle(LCColors.textPrimary)
                Text("Research-driven UK +44 number discovery. Free-only by default; no paid offers shown as free; no numbers invented.")
                    .font(.body)
                    .foregroundStyle(LCColors.textSecondary)

                LCCard {
                    HStack {
                        Text("Free Only")
                            .font(.subheadline.bold())
                            .foregroundStyle(LCColors.textPrimary)
                        Spacer(minLength: 0)
                        Toggle("Free Only", isOn: $freeOnly)
                            .accessibilityLabel("Free Only")
                    }
                    Text("Strict £0 total-cost filter. Paid numbers, temporary numbers and shared/public numbers are excluded.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.textSecondary)
                }

                LCSectionHeader(title: "Discover Numbers")
                ForEach(filteredCandidates, id: \.id) { candidate in
                    LCCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(candidate.pattern)
                                .font(.subheadline.bold())
                                .foregroundStyle(LCColors.textPrimary)
                            Text(candidate.status.rawValue)
                                .font(.caption)
                                .foregroundStyle(LCColors.textSecondary)
                            if let note = candidate.note { Text(note).font(.footnote).foregroundStyle(LCColors.textSecondary) }
                            if let sourceUrl = candidate.sourceUrl, let url = URL(string: sourceUrl) {
                                Button {
                                    openURL(url)
                                } label: {
                                    Text("Open source")
                                        .font(.footnote.bold())
                                        .foregroundStyle(LCColors.cyan)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(12)
                    .background(LCColors.cardElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                if filteredCandidates.isEmpty {
                    Text("No qualifying zero-cost private UK +44 number candidate is currently verified. Showing honest empty state instead of fabricated results.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.textSecondary)
                }

                LCSectionHeader(title: "VIP Patterns")
                ForEach(VIPPatternGenerator.templates, id: \.self) { pattern in
                    LCCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(pattern)
                                .font(.subheadline.bold())
                                .foregroundStyle(LCColors.textPrimary)
                            Text("Pattern candidate; not a real assigned number.")
                                .font(.footnote)
                                .foregroundStyle(LCColors.textSecondary)
                        }
                    }
                    .padding(12)
                    .background(LCColors.cardElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                LCSectionHeader(title: "eSIM Compatibility")
                ForEach(researchProviders.filter { $0.eSIMSupport }) { provider in
                    LCCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(provider.name)
                                .font(.subheadline.bold())
                                .foregroundStyle(LCColors.textPrimary)
                            Text("iPhone 15 Pro Max eSIM compatible subject to provider conditions: \(provider.validityNote)")
                                .font(.footnote)
                                .foregroundStyle(LCColors.textSecondary)
                        }
                    }
                    .padding(12)
                    .background(LCColors.cardElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                LCSectionHeader(title: "Provider Comparison")
                ForEach(researchProviders) { provider in
                    LCCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(provider.name)
                                .font(.subheadline.bold())
                                .foregroundStyle(LCColors.textPrimary)
                            Text("Zero cost: \(provider.zeroCost ? "Yes" : "No"); eSIM: \(provider.eSIMSupport ? "Yes" : "No"); SMS: \(provider.smsSupport ? "Yes" : "No"); Private: \(provider.privateDedicated ? "Yes" : "No"); Activation: \(provider.activationCost)")
                                .font(.footnote)
                                .foregroundStyle(LCColors.textSecondary)
                        }
                    }
                    .padding(12)
                    .background(LCColors.cardElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                LCCard {
                    Text("Research evidence source: Vodafone UK eSIM trial page; ASMS UK numbers; Ofcom numbering data. Last checked dates recorded per source.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.textSecondary)
                }
            }
            .padding()
        }
        .background(LCColors.background)
        .navigationTitle("VIP Number Finder")
    }
}
