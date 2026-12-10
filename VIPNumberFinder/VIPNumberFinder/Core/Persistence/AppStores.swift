import Foundation
import SwiftUI

@MainActor
final class SavedOffersStore: ObservableObject {
    @Published private(set) var saved: [SavedOffer] = []
    private let defaults: UserDefaults
    private let key = "vipfinder.savedOffers.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        load()
    }

    func isSaved(_ offer: NumberOffer) -> Bool {
        saved.contains { $0.offer.id == offer.id }
    }

    func toggle(_ offer: NumberOffer) {
        if let index = saved.firstIndex(where: { $0.offer.id == offer.id }) {
            saved.remove(at: index)
        } else {
            saved.insert(SavedOffer(offer: offer, savedAt: Date()), at: 0)
        }
        persist()
    }

    func remove(id: String) {
        saved.removeAll { $0.offer.id == id }
        persist()
    }

    private func load() {
        guard let data = defaults.data(forKey: key),
              let decoded = try? JSONDecoder().decode([SavedOffer].self, from: data) else { return }
        saved = decoded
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
    private let key = "vipfinder.searchHistory.v1"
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
