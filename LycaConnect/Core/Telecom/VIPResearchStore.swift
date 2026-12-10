import Foundation

struct SavedVIPCandidate: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    let pattern: String
    let statusRaw: String
    let zeroCost: Bool
    let savedAt: Date
}

@MainActor
final class VIPResearchStore: ObservableObject {
    @Published private(set) var saved: [SavedVIPCandidate] = []
    @Published private(set) var history: [String] = []

    private let defaults: UserDefaults
    private let savedKey = "vip.saved"
    private let historyKey = "vip.history"
    private let maxHistory = 20

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        load()
    }

    func save(pattern: String, statusRaw: String, zeroCost: Bool) {
        guard !saved.contains(where: { $0.pattern == pattern }) else { return }
        saved.append(SavedVIPCandidate(id: UUID(), pattern: pattern, statusRaw: statusRaw, zeroCost: zeroCost, savedAt: Date()))
        persist()
    }

    func remove(id: UUID) {
        saved.removeAll { $0.id == id }
        persist()
    }

    func isSaved(pattern: String) -> Bool {
        saved.contains { $0.pattern == pattern }
    }

    func recordSearch(_ query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        history.removeAll { $0.caseInsensitiveCompare(trimmed) == .orderedSame }
        history.insert(trimmed, at: 0)
        if history.count > maxHistory {
            history = Array(history.prefix(maxHistory))
        }
        persist()
    }

    func clearHistory() {
        history = []
        persist()
    }

    private func load() {
        if let data = defaults.data(forKey: savedKey),
           let decoded = try? JSONDecoder().decode([SavedVIPCandidate].self, from: data) {
            saved = decoded
        }
        history = defaults.stringArray(forKey: historyKey) ?? []
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(saved) {
            defaults.set(data, forKey: savedKey)
        }
        defaults.set(history, forKey: historyKey)
    }
}
