import Combine
import Foundation

@MainActor
final class SearchViewModel: ObservableObject {
    @Published var query: String = ""
    @Published private(set) var patternMatches: [NumberPatternTemplate] = NumberPatternEngine.catalog
    @Published private(set) var isSearching = false

    private let repository: NumberOfferRepository
    private let history: SearchHistoryStore
    private let patternEngine = NumberPatternEngine()

    init(repository: NumberOfferRepository, history: SearchHistoryStore) {
        self.repository = repository
        self.history = history
    }

    func search(recordHistory: Bool = true) async {
        isSearching = true
        patternMatches = patternEngine.matches(query: query)
        await repository.refresh(query: query)
        if recordHistory {
            history.record(query)
        }
        isSearching = false
    }

    func searchFromHistory(_ entry: SearchHistoryEntry) async {
        query = entry.query
        await search()
    }
}
