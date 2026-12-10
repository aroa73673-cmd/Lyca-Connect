import SwiftUI

struct SearchView: View {
    @EnvironmentObject private var historyStore: SearchHistoryStore
    @EnvironmentObject private var savedStore: SavedOffersStore

    @StateObject private var viewModel = SearchViewModel()
    @State private var showingFilters = false
    @State private var selectedOffer: NumberOffer?
    @State private var didInitialSearch = false
    @FocusState private var searchFocused: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                VNFBackground()
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        header
                        searchBar
                        if !viewModel.hasSearched, !historyStore.history.isEmpty {
                            recentSearches
                        }
                        if viewModel.hasSearched || viewModel.isSearching {
                            sourceStatus
                        }
                        if viewModel.isSearching {
                            searchingCard
                        }
                        if let errorSummary = viewModel.sourceErrorSummary {
                            sourceErrors(errorSummary)
                        }
                        if viewModel.hasSearched {
                            resultsHeader
                            resultsSection
                        } else {
                            discoverCard
                        }
                        accuracyNote
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 28)
                }
                .scrollDismissesKeyboard(.immediately)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $selectedOffer) { offer in
                OfferDetailView(offer: offer)
            }
            .sheet(isPresented: $showingFilters) {
                FilterSheet(filters: $viewModel.filters)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
            }
            .onChange(of: viewModel.filters) { _, _ in viewModel.applyFilters() }
            .onChange(of: viewModel.sort) { _, _ in viewModel.applyFilters() }
            .task {
                guard !didInitialSearch else { return }
                didInitialSearch = true
                guard shouldAutoSearch else { return }
                if viewModel.query.isEmpty { viewModel.query = "777" }
                await runSearch()
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("VIP NUMBER FINDER")
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .tracking(2.2)
                .foregroundStyle(VNFTheme.cyan)
            Text("Find a number worth keeping")
                .font(VNFTheme.title(30))
                .foregroundStyle(VNFTheme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            Text("Live searches of official UK provider inventories. No invented numbers, prices or availability.")
                .font(VNFTheme.body(13))
                .foregroundStyle(VNFTheme.textSecondary)
        }
        .padding(.top, 12)
    }

    private var searchBar: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(VNFTheme.cyan)
                TextField("Pattern or digits, e.g. 777, 1234", text: $viewModel.query)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(VNFTheme.textPrimary)
                    .keyboardType(.numbersAndPunctuation)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($searchFocused)
                    .submitLabel(.search)
                    .onSubmit { Task { await runSearch() } }
                    .accessibilityIdentifier("searchField")
                if !viewModel.query.isEmpty {
                    Button {
                        viewModel.query = ""
                        viewModel.applyFilters()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(VNFTheme.textMuted)
                    }
                }
                Button {
                    Task { await runSearch() }
                } label: {
                    Text("Search")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(Color(hex: 0x04121F))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(VNFTheme.cyan)
                        .clipShape(Capsule())
                }
                .accessibilityIdentifier("searchButton")
            }
            .padding(12)
            .background(VNFTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(VNFTheme.cyan.opacity(0.25), lineWidth: 1)
            }

            HStack(spacing: 10) {
                Button { showingFilters = true } label: {
                    Label("Filters", systemImage: "slider.horizontal.3")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(VNFTheme.textPrimary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.white.opacity(0.07))
                        .clipShape(Capsule())
                }
                .accessibilityIdentifier("filtersButton")

                Menu {
                    Picker("Sort", selection: $viewModel.sort) {
                        ForEach(OfferSort.allCases) { sort in
                            Text(sort.rawValue).tag(sort)
                        }
                    }
                } label: {
                    Label(viewModel.sort.rawValue, systemImage: "arrow.up.arrow.down")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(VNFTheme.textPrimary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.white.opacity(0.07))
                        .clipShape(Capsule())
                }

                Spacer()

                Text("\(viewModel.results.count) results")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(VNFTheme.textSecondary)
                    .accessibilityIdentifier("resultCount")
            }
        }
    }

    private var recentSearches: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Recent searches")
                    .font(VNFTheme.heading(15))
                    .foregroundStyle(VNFTheme.textPrimary)
                Spacer()
                Button("Clear") { historyStore.clear() }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(VNFTheme.textMuted)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(historyStore.history) { entry in
                        Button {
                            viewModel.query = entry.query
                            Task { await runSearch() }
                        } label: {
                            Text(entry.query)
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundStyle(VNFTheme.cyan)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(VNFTheme.cyan.opacity(0.1))
                                .clipShape(Capsule())
                        }
                    }
                }
            }
        }
    }

    private var sourceStatus: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(viewModel.sourceRuns) { run in
                    HStack(spacing: 6) {
                        VNFStatusDot(color: run.errorMessage == nil ? VNFTheme.green : VNFTheme.gold)
                        Text(run.sourceName)
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .foregroundStyle(VNFTheme.textSecondary)
                        Text(run.errorMessage == nil ? "\(run.offers.count)" : "!")
                            .font(.system(size: 11, weight: .heavy, design: .rounded))
                            .foregroundStyle(run.errorMessage == nil ? VNFTheme.cyan : VNFTheme.gold)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.06))
                    .clipShape(Capsule())
                }
            }
        }
    }

    private var searchingCard: some View {
        VNFCard {
            HStack(spacing: 12) {
                ProgressView().tint(VNFTheme.cyan)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Searching live provider inventories")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(VNFTheme.textPrimary)
                    Text("Official NumberMarket, GoldNumbers4You and 1pMobile sources.")
                        .font(VNFTheme.body(12))
                        .foregroundStyle(VNFTheme.textSecondary)
                }
                Spacer()
            }
        }
    }

    private func sourceErrors(_ summary: String) -> some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 6) {
                Label("Some sources could not be read", systemImage: "exclamationmark.triangle.fill")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(VNFTheme.gold)
                Text(summary)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundStyle(VNFTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Text("No cached or made-up results are substituted. Try again later or open the provider directly.")
                    .font(VNFTheme.body(12))
                    .foregroundStyle(VNFTheme.textMuted)
            }
        }
    }

    private var resultsHeader: some View {
        HStack {
            VNFSectionHeader(title: "Live offers", subtitle: "Tap an offer for details and porting guidance.")
            Spacer()
            if let last = viewModel.lastSearchAt {
                Text(last.formatted(date: .omitted, time: .shortened))
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundStyle(VNFTheme.textMuted)
            }
        }
    }

    @ViewBuilder
    private var resultsSection: some View {
        if viewModel.isSearching {
            EmptyView()
        } else if viewModel.results.isEmpty {
            VNFCard {
                VNFEmptyState(
                    systemImage: viewModel.sourceErrorSummary == nil ? "number.circle" : "wifi.exclamationmark",
                    title: "No live matches",
                    message: viewModel.sourceErrorSummary == nil
                        ? "No available numbers from the live sources match this search and filter set. Try another pattern or widen the price range."
                        : "All live sources failed. Nothing is shown rather than showing stale or invented data."
                )
            }
        } else {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.results) { offer in
                    OfferCard(offer: offer,
                              isSaved: savedStore.isSaved(offer),
                              onToggleSave: { savedStore.toggle(offer) })
                        .contentShape(Rectangle())
                        .onTapGesture { selectedOffer = offer }
                        .accessibilityAddTraits(.isButton)
                }
            }
        }
    }

    private var discoverCard: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 10) {
                Label("Start with a memorable pattern", systemImage: "sparkles")
                    .font(VNFTheme.heading(16))
                    .foregroundStyle(VNFTheme.textPrimary)
                Text("Try 777, 1234, 8888 or the last digits you already know. Results come only from live provider searches.")
                    .font(VNFTheme.body(13))
                    .foregroundStyle(VNFTheme.textSecondary)
                HStack(spacing: 8) {
                    ForEach(["777", "1234", "8888"], id: \.self) { suggestion in
                        Button {
                            viewModel.query = suggestion
                            Task { await runSearch() }
                        } label: {
                            Text(suggestion)
                                .font(.system(size: 13, weight: .bold, design: .monospaced))
                                .foregroundStyle(VNFTheme.cyan)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(VNFTheme.cyan.opacity(0.1))
                                .clipShape(Capsule())
                        }
                    }
                }
            }
        }
    }

    private var accuracyNote: some View {
        Text("Prices, networks and availability belong to each provider. Always confirm on the provider's checkout page before paying. This app never invents inventory.")
            .font(.system(size: 11))
            .foregroundStyle(VNFTheme.textMuted)
            .padding(.top, 6)
    }

    private var shouldAutoSearch: Bool {
        if CommandLine.arguments.contains("-skipAutoSearch") { return false }
        if ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil { return false }
        return true
    }

    private func runSearch() async {
        searchFocused = false
        await viewModel.search()
        if let recorded = viewModel.lastRecordedQuery {
            historyStore.record(recorded)
            viewModel.lastRecordedQuery = nil
        }
    }
}

struct OfferCard: View {
    let offer: NumberOffer
    let isSaved: Bool
    let onToggleSave: () -> Void

    var body: some View {
        VNFCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(offer.displayTitle)
                            .font(VNFTheme.mono(offer.kind == .individualNumber ? 23 : 17))
                            .foregroundStyle(VNFTheme.textPrimary)
                            .lineLimit(2)
                            .minimumScaleFactor(0.7)
                        Text(offer.sourceName)
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .foregroundStyle(VNFTheme.textMuted)
                    }
                    Spacer()
                    Button(action: onToggleSave) {
                        Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(isSaved ? VNFTheme.gold : VNFTheme.textSecondary)
                            .padding(6)
                    }
                }
                HStack(spacing: 6) {
                    VNFBadge(text: offer.isAvailable ? "Available now" : "Availability unconfirmed",
                             tone: offer.isAvailable ? .live : .warn,
                             systemImage: offer.isAvailable ? "checkmark.circle.fill" : "questionmark.circle")
                    if let network = offer.network {
                        VNFBadge(text: network, tone: .source, systemImage: "antenna.radiowaves.left.and.right")
                    }
                    if offer.eSIMStatus == .advertisedByProvider {
                        VNFBadge(text: "eSIM advertised", tone: .gold, systemImage: "simcard")
                    }
                }
                if !offer.patternTags.isEmpty {
                    Text(offer.patternTags.prefix(3).joined(separator: " · "))
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundStyle(VNFTheme.purple)
                }
                HStack(alignment: .center) {
                    VNFPriceText(price: offer.price, display: offer.priceDisplay)
                    Spacer()
                    Text("View details")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(VNFTheme.cyan)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(VNFTheme.cyan)
                }
            }
        }
    }
}
