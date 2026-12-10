import Combine
import Foundation

@MainActor
final class SavedNumberStore: ObservableObject {
    @Published private(set) var saved: [SavedNumber] = []
    private let defaults: UserDefaults
    private let key = "vipfinder.savedNumbers.v2"
    private let engine = ZeroCostEligibilityEngine()

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        load()
    }

    func isSaved(_ offer: ZeroCostOffer) -> Bool {
        saved.contains { $0.offer.id == offer.id }
    }

    @discardableResult
    func toggle(_ offer: ZeroCostOffer) -> Bool {
        guard offer.status == .verifiedFree, engine.isQualifying(offer) else { return false }
        if let index = saved.firstIndex(where: { $0.offer.id == offer.id }) {
            saved.remove(at: index)
        } else {
            saved.insert(SavedNumber(offer: offer, savedAt: Date()), at: 0)
        }
        persist()
        return true
    }

    func remove(id: String) {
        saved.removeAll { $0.offer.id == id }
        persist()
    }

    func needsReverification(_ savedNumber: SavedNumber) -> Bool {
        !engine.isQualifying(savedNumber.offer)
    }

    private func load() {
        guard let data = defaults.data(forKey: key),
              let decoded = try? JSONDecoder().decode([SavedNumber].self, from: data) else { return }
        saved = decoded.filter { $0.offer.status == .verifiedFree }
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(saved) {
            defaults.set(data, forKey: key)
        }
    }
}

@MainActor
final class SearchHistoryStore: ObservableObject {
    @Published private(set) var history: [SearchHistoryEntry] = []
    private let defaults: UserDefaults
    private let key = "vipfinder.searchHistory.v2"
    private let cap = 20

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        load()
    }

    func record(_ query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 2 else { return }
        history.removeAll { $0.query.caseInsensitiveCompare(trimmed) == .orderedSame }
        history.insert(SearchHistoryEntry(query: trimmed, searchedAt: Date()), at: 0)
        if history.count > cap { history.removeLast(history.count - cap) }
        persist()
    }

    func clear() {
        history = []
        persist()
    }

    private func load() {
        guard let data = defaults.data(forKey: key),
              let decoded = try? JSONDecoder().decode([SearchHistoryEntry].self, from: data) else { return }
        history = decoded
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(history) {
            defaults.set(data, forKey: key)
        }
    }
}
