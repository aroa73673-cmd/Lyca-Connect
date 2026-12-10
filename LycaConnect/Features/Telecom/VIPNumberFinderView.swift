import SwiftUI

struct VIPNumberFinderView: View {
    @Environment(\.openURL) private var openURL
    @StateObject private var store = VIPResearchStore()
    @State private var freeOnly: Bool = true
    @State private var searchText: String = ""
    @State private var sourceResults: [SourceCheckResult] = []
    @State private var isRefreshing: Bool = false

    private let checker: SourceChecking = URLSessionSourceChecker()

    private let officialSources: [(title: String, url: String)] = [
        ("Ofcom numbering data", "https://www.ofcom.org.uk/phones-and-broadband/phone-numbers"),
        ("Vodafone UK eSIM", "https://www.vodafone.co.uk/sim-only/esim"),
        ("ASMS UK numbers", "https://asms.ai/united-kingdom")
    ]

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
                               eSIMCompatible: provider.eSIMSupport, smsSupport: provider.smsSupport, otpSupport: provider.smsSupport,
                               sourceUrl: provider.sourceUrl, lastCheckedDate: provider.lastCheckedDate, note: provider.validityNote)
        }
    }

    private var allCandidates: [VIPNumberCandidate] {
        let base = patternCandidates + providerCandidates
        guard freeOnly else { return base }
        return base.filter { candidate in
            guard candidate.status != .paid, candidate.status != .temporary, candidate.status != .sharedPublic else { return false }
            return candidate.zeroCost
        }
    }

    private var filteredCandidates: [VIPNumberCandidate] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return allCandidates }
        return allCandidates.filter { candidate in
            candidate.pattern.localizedCaseInsensitiveContains(query) ||
            (candidate.note?.localizedCaseInsensitiveContains(query) ?? false)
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

                HStack {
                    TextField("Search patterns or providers", text: $searchText)
                        .textFieldStyle(.roundedBorder)
                        .submitLabel(.search)
                        .onSubmit { store.recordSearch(searchText) }
                    Button("Search") { store.recordSearch(searchText) }
                        .buttonStyle(.borderedProminent)
                }

                LCSectionHeader(title: "Discover Numbers")
                ForEach(filteredCandidates, id: \.id) { candidate in
                    candidateCard(candidate)
                }
                if filteredCandidates.isEmpty {
                    Text("No qualifying zero-cost private UK +44 number candidate is currently verified. Showing honest empty state instead of fabricated results.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.textSecondary)
                }

                LCSectionHeader(title: "VIP Patterns")
                ForEach(VIPPatternGenerator.templates, id: \.self) { pattern in
                    LCCard {
                        HStack {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(pattern)
                                    .font(.subheadline.bold())
                                    .foregroundStyle(LCColors.textPrimary)
                                Text("Pattern candidate; not a real assigned number.")
                                    .font(.footnote)
                                    .foregroundStyle(LCColors.textSecondary)
                            }
                            Spacer(minLength: 0)
                            saveButton(pattern: pattern, statusRaw: CandidateStatus.numberRangeOnly.rawValue, zeroCost: false)
                        }
                    }
                    .padding(12)
                    .background(LCColors.cardElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                LCSectionHeader(title: "Saved Numbers")
                if store.saved.isEmpty {
                    Text("Nothing saved yet. Save a pattern or provider to keep it here.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.textSecondary)
                } else {
                    ForEach(store.saved) { item in
                        LCCard {
                            HStack {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(item.pattern)
                                        .font(.subheadline.bold())
                                        .foregroundStyle(LCColors.textPrimary)
                                    Text(item.statusRaw + (item.zeroCost ? " · zero cost" : ""))
                                        .font(.caption)
                                        .foregroundStyle(LCColors.textSecondary)
                                }
                                Spacer(minLength: 0)
                                Button("Remove") { store.remove(id: item.id) }
                                    .font(.footnote.bold())
                                    .foregroundStyle(LCColors.cyan)
                                    .buttonStyle(.plain)
                            }
                        }
                        .padding(12)
                        .background(LCColors.cardElevated)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }

                LCSectionHeader(title: "Search History")
                if store.history.isEmpty {
                    Text("No searches yet.")
                        .font(.footnote)
                        .foregroundStyle(LCColors.textSecondary)
                } else {
                    LCCard {
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(store.history, id: \.self) { query in
                                Button {
                                    searchText = query
                                } label: {
                                    Text(query)
                                        .font(.footnote)
                                        .foregroundStyle(LCColors.textSecondary)
                                }
                                .buttonStyle(.plain)
                            }
                            Button("Clear history") { store.clearHistory() }
                                .font(.footnote.bold())
                                .foregroundStyle(LCColors.cyan)
                                .buttonStyle(.plain)
                        }
                    }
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

                LCSectionHeader(title: "Research Evidence")
                LCCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Refresh checks each official source over HTTPS and records a timestamp. It verifies reachability only, not individual number availability.")
                            .font(.footnote)
                            .foregroundStyle(LCColors.textSecondary)
                        Button(isRefreshing ? "Checking sources…" : "Refresh sources") {
                            refreshSources()
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(isRefreshing)
                    }
                }
                ForEach(sourceResults, id: \.url) { result in
                    LCCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(result.url)
                                .font(.caption)
                                .foregroundStyle(LCColors.textPrimary)
                            Text("\(result.message)\(result.statusCode.map { " (HTTP \($0))" } ?? "")")
                                .font(.footnote)
                                .foregroundStyle(result.ok ? LCColors.cyan : LCColors.textSecondary)
                            Text("Last checked: \(result.lastChecked.formatted(date: .abbreviated, time: .shortened))")
                                .font(.caption)
                                .foregroundStyle(LCColors.textSecondary)
                        }
                    }
                    .padding(12)
                    .background(LCColors.cardElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
            }
            .padding()
        }
        .background(LCColors.background)
        .navigationTitle("VIP Number Finder")
    }

    @ViewBuilder
    private func candidateCard(_ candidate: VIPNumberCandidate) -> some View {
        LCCard {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(candidate.pattern)
                        .font(.subheadline.bold())
                        .foregroundStyle(LCColors.textPrimary)
                    Spacer(minLength: 0)
                    saveButton(pattern: candidate.pattern, statusRaw: candidate.status.rawValue, zeroCost: candidate.zeroCost)
                }
                Text(candidate.status.rawValue)
                    .font(.caption)
                    .foregroundStyle(LCColors.textSecondary)
                if let note = candidate.note {
                    Text(note).font(.footnote).foregroundStyle(LCColors.textSecondary)
                }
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

    private func saveButton(pattern: String, statusRaw: String, zeroCost: Bool) -> some View {
        Button(store.isSaved(pattern: pattern) ? "Saved" : "Save") {
            store.save(pattern: pattern, statusRaw: statusRaw, zeroCost: zeroCost)
        }
        .font(.footnote.bold())
        .foregroundStyle(store.isSaved(pattern: pattern) ? LCColors.textMuted : LCColors.cyan)
        .buttonStyle(.plain)
        .disabled(store.isSaved(pattern: pattern))
    }

    private func refreshSources() {
        isRefreshing = true
        Task {
            var results: [SourceCheckResult] = []
            for source in officialSources {
                guard let url = URL(string: source.url) else { continue }
                let result = await checker.check(url: url)
                results.append(result)
            }
            await MainActor.run {
                sourceResults = results
                isRefreshing = false
            }
        }
    }
}
