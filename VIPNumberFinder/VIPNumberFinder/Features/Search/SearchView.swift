import SwiftUI

struct SearchView: View {
    @EnvironmentObject private var repository: NumberOfferRepository
    @EnvironmentObject private var savedStore: SavedNumberStore
    @EnvironmentObject private var historyStore: SearchHistoryStore
    @StateObject private var model: SearchViewModel
    @FocusState private var searchFocused: Bool

    @MainActor
    init(repository: NumberOfferRepository, history: SearchHistoryStore) {
        _model = StateObject(wrappedValue: SearchViewModel(repository: repository, history: history))
    }

    private var adaptiveColumns: [GridItem] {
        [GridItem(.adaptive(minimum: 300), spacing: 12)]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    hero
                    searchCard
                    statusSection

                    if repository.hasLoaded && repository.qualifyingOffers.isEmpty {
                        emptyStateCard
                    }

                    if !repository.qualifyingOffers.isEmpty {
                        resultsSection
                    }

                    patternSection
                    recentSection
                    policyNote
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: 900)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(VNFBackground())
            .navigationTitle("Search")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: ZeroCostOffer.self) { offer in
                NumberDetailView(offer: offer)
            }
            .task {
                if !repository.hasLoaded {
                    await model.search(recordHistory: false)
                }
            }
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: "sparkles")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(VNFTheme.gold)
                Text("VIP Number Finder")
                    .font(VNFTheme.title(28))
                    .foregroundStyle(VNFTheme.textPrimary)
                    .accessibilityIdentifier("appTitle")
            }
            Text("Zero-cost UK number discovery. Only numbers that pass every verification check appear in results.")
                .font(VNFTheme.body(14))
                .foregroundStyle(VNFTheme.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 6)
    }

    private var searchCard: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(VNFTheme.cyan)
                    TextField("Search a pattern, digits or provider", text: $model.query)
                        .font(VNFTheme.body(15))
                        .foregroundStyle(VNFTheme.textPrimary)
                        .focused($searchFocused)
                        .submitLabel(.search)
                        .onSubmit {
                            Task { await model.search() }
                        }
                        .accessibilityIdentifier("searchField")
                    if !model.query.isEmpty {
                        Button {
                            model.query = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(VNFTheme.textMuted)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(12)
                .background(Color.white.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                VNFPrimaryButton(
                    title: model.isSearching || repository.isRefreshing ? "Verifying official evidence" : "Run zero-cost verification",
                    systemImage: "checkmark.shield.fill"
                ) {
                    searchFocused = false
                    Task { await model.search() }
                }
                .accessibilityIdentifier("runVerificationButton")

                Text("Pattern searches show masked examples only. They never create or imply an available number.")
                    .font(VNFTheme.body(12))
                    .foregroundStyle(VNFTheme.textMuted)
            }
        }
    }

    @ViewBuilder
    private var statusSection: some View {
        if repository.isRefreshing {
            HStack(spacing: 10) {
                ProgressView().tint(VNFTheme.cyan)
                Text("Checking the provider evidence register...")
                    .font(VNFTheme.body(13))
                    .foregroundStyle(VNFTheme.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else if let error = repository.errorMessage {
            VNFCard {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Verification refresh failed", systemImage: "wifi.exclamationmark")
                        .font(VNFTheme.heading(16))
                        .foregroundStyle(VNFTheme.red)
                    Text(error)
                        .font(VNFTheme.body(13))
                        .foregroundStyle(VNFTheme.textSecondary)
                    Text("Previously loaded evidence is kept. Retry when the connection is available.")
                        .font(VNFTheme.body(12))
                        .foregroundStyle(VNFTheme.textMuted)
                    VNFSecondaryButton(title: "Retry verification", systemImage: "arrow.clockwise") {
                        Task { await model.search(recordHistory: false) }
                    }
                }
            }
        } else if repository.hasLoaded {
            HStack(spacing: 8) {
                VNFBadge(text: "\(repository.providerCount) providers checked", tone: .source, systemImage: "building.2")
                VNFBadge(text: "\(repository.qualifyingCount) verified free", tone: repository.qualifyingCount > 0 ? .live : .neutral, systemImage: "checkmark.seal")
                if repository.rejectedCount > 0 {
                    VNFBadge(text: "\(repository.rejectedCount) rejected", tone: .danger, systemImage: "xmark.octagon")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var emptyStateCard: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 12) {
                VNFEmptyState(
                    systemImage: "checkmark.shield",
                    title: "No verified-free numbers right now",
                    message: "No UK provider currently clears every zero-cost check. Free SIM offers that later require a plan, top-up, card, trial or eligibility condition are excluded. A number will appear here only when activation and keeping it are verified at zero total cost."
                )
                HStack(spacing: 8) {
                    VNFBadge(text: "Only Verified Free is listed", tone: .live, systemImage: "checkmark.seal.fill")
                    VNFBadge(text: "No paid listings", tone: .neutral, systemImage: "nosign")
                }
                NavigationLink {
                    EvidenceView()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "doc.text.magnifyingglass")
                        Text("Inspect the provider evidence register")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .foregroundStyle(VNFTheme.cyan)
                    .padding(12)
                    .background(VNFTheme.cyan.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("evidenceRegisterLink")
            }
        }
    }

    private var resultsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            VNFSectionHeader(
                title: "Verified-free numbers",
                subtitle: "Every row passed the eligibility engine and has current official evidence."
            )
            LazyVGrid(columns: adaptiveColumns, spacing: 12) {
                ForEach(repository.qualifyingOffers) { offer in
                    NavigationLink(value: offer) {
                        offerCard(offer)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func offerCard(_ offer: ZeroCostOffer) -> some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    VNFStatusBadge(status: offer.status)
                    Spacer()
                    if savedStore.isSaved(offer) {
                        Image(systemName: "bookmark.fill").foregroundStyle(VNFTheme.gold)
                    }
                }
                Text(offer.displayNumber ?? "Verified number")
                    .font(VNFTheme.mono())
                    .foregroundStyle(VNFTheme.textPrimary)
                Text("\(offer.provider) • \(offer.network)")
                    .font(VNFTheme.body(12))
                    .foregroundStyle(VNFTheme.textSecondary)
                Text("Re-verified \(offer.verifiedAt.formatted(date: .abbreviated, time: .omitted))")
                    .font(VNFTheme.body(11))
                    .foregroundStyle(VNFTheme.textMuted)
            }
        }
    }

    private var patternSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            VNFSectionHeader(
                title: "Pattern examples",
                subtitle: "Masked templates show the kinds of memorable shapes people search for. They are not available numbers."
            )
            if model.patternMatches.isEmpty {
                Text("No pattern template matches that search. Try repeated digits, mirror, sequence or a short digit run.")
                    .font(VNFTheme.body(13))
                    .foregroundStyle(VNFTheme.textMuted)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                LazyVGrid(columns: adaptiveColumns, spacing: 12) {
                    ForEach(model.patternMatches) { template in
                        VNFCard {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(template.maskedExample)
                                    .font(VNFTheme.mono(20))
                                    .foregroundStyle(VNFTheme.gold)
                                Text(template.name)
                                    .font(VNFTheme.heading(15))
                                    .foregroundStyle(VNFTheme.textPrimary)
                                Text(template.explanation)
                                    .font(VNFTheme.body(12))
                                    .foregroundStyle(VNFTheme.textSecondary)
                                Text(NumberPatternTemplate.exampleLabel)
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .foregroundStyle(VNFTheme.textMuted)
                                    .textCase(.uppercase)
                                    .padding(.top, 2)
                            }
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var recentSection: some View {
        if !historyStore.history.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    VNFSectionHeader(title: "Recent searches")
                    Button("Clear") { historyStore.clear() }
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(VNFTheme.textMuted)
                        .buttonStyle(.plain)
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(historyStore.history) { entry in
                            Button {
                                Task { await model.searchFromHistory(entry) }
                            } label: {
                                Text(entry.query)
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                                    .foregroundStyle(VNFTheme.textPrimary)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 7)
                                    .background(Color.white.opacity(0.07))
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    private var policyNote: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("How results are gated")
                .font(VNFTheme.heading(15))
                .foregroundStyle(VNFTheme.textPrimary)
            Text("Zero-cost checks run in the data layer, not only in the interface. Conditional, Unverified, Expired and Rejected evidence can never enter the results list, even if a provider response claims the number is free.")
                .font(VNFTheme.body(12))
                .foregroundStyle(VNFTheme.textSecondary)
            Text("Official terms are re-checked on a 30-day freshness cycle. A numbering allocation is never treated as proof that a specific number is available.")
                .font(VNFTheme.body(12))
                .foregroundStyle(VNFTheme.textMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 4)
    }
}
