import Foundation

actor VIPSearchService {
    struct CacheEntry {
        let offers: [NumberOffer]
        let fetchedAt: Date
    }

    private let sources: [any NumberSource]
    private var cache: [String: CacheEntry] = [:]
    private let cacheTTL: TimeInterval = 300

    init(sources: [any NumberSource] = SourceCatalog.liveSources()) {
        self.sources = sources
    }

    func search(query: String) async -> [SourceRun] {
        let key = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let cachedSnapshot = cache
        let now = Date()
        let ttl = cacheTTL

        let runs = await withTaskGroup(of: SourceRun.self, returning: [SourceRun].self) { group in
            for source in sources {
                group.addTask {
                    let started = Date()
                    if let entry = cachedSnapshot[source.id + "|" + key],
                       now.timeIntervalSince(entry.fetchedAt) < ttl {
                        return SourceRun(sourceId: source.id, sourceName: source.name,
                                         offers: entry.offers, errorMessage: nil,
                                         fetchedAt: entry.fetchedAt, duration: 0)
                    }
                    do {
                        let offers = try await source.search(query: key, limit: 150)
                        return SourceRun(sourceId: source.id, sourceName: source.name,
                                         offers: offers, errorMessage: nil,
                                         fetchedAt: Date(), duration: Date().timeIntervalSince(started))
                    } catch {
                        return SourceRun(sourceId: source.id, sourceName: source.name,
                                         offers: [], errorMessage: error.localizedDescription,
                                         fetchedAt: Date(), duration: Date().timeIntervalSince(started))
                    }
                }
            }
            var results: [SourceRun] = []
            for await run in group { results.append(run) }
            return results
        }

        for run in runs where run.errorMessage == nil {
            cache[run.sourceId + "|" + key] = CacheEntry(offers: run.offers, fetchedAt: run.fetchedAt)
        }
        if cache.count > 40 { cache.removeAll() }
        return runs
    }
}

@MainActor
final class SearchViewModel: ObservableObject {
    @Published var query: String = ""
    @Published var filters = SearchFilters()
    @Published var sort: OfferSort = .priceLowHigh
    @Published private(set) var runs: [SourceRun] = []
    @Published private(set) var results: [NumberOffer] = []
    @Published private(set) var isSearching = false
    @Published private(set) var lastSearchAt: Date?
    @Published private(set) var hasSearched = false

    private let service: VIPSearchService
    var lastRecordedQuery: String?

    init(service: VIPSearchService = VIPSearchService()) {
        self.service = service
    }

    var sourceRuns: [SourceRun] { runs }

    var sourceErrorSummary: String? {
        let failures = runs.filter { $0.errorMessage != nil }
        guard !failures.isEmpty else { return nil }
        return failures.map { "\($0.sourceName): \($0.errorMessage ?? "failed")" }.joined(separator: "\n")
    }

    func search() async {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard q.count >= 2 else {
            runs = []
            results = []
            hasSearched = false
            return
        }
        isSearching = true
        let fetched = await service.search(query: q)
        runs = fetched
        applyFilters()
        lastSearchAt = Date()
        hasSearched = true
        lastRecordedQuery = results.isEmpty ? nil : q
        isSearching = false
    }

    func applyFilters() {
        var merged = Dictionary(grouping: runs.flatMap { $0.offers }, by: { $0.id }).compactMap { $0.value.first }
        merged = merged.filter { filters.matches($0) && ($0.kind == .providerProduct || $0.matches(query: query)) }
        switch sort {
        case .priceLowHigh:
            merged.sort { ($0.price ?? .greatestFiniteMagnitude) < ($1.price ?? .greatestFiniteMagnitude) }
        case .priceHighLow:
            merged.sort { ($0.price ?? -1) > ($1.price ?? -1) }
        case .newest:
            merged.sort { $0.fetchedAt > $1.fetchedAt }
        }
        results = merged
    }
}
