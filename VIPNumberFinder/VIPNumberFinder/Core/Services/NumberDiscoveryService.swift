import Foundation

struct NumberDiscoveryService: Sendable {
    let verification: ProviderVerificationService

    init(verification: ProviderVerificationService = ProviderVerificationService()) {
        self.verification = verification
    }

    func discover(query: String = "", now: Date = Date()) async -> DiscoveryReport {
        let results = verification.verifyAll(now: now)
        let qualified = verification.qualifyingOffers(from: verification.pendingCandidates(), now: now)
        let matched = qualified.filter { matches($0, query: query) }
        return DiscoveryReport(
            query: query,
            evidence: results.map(\.evidence),
            candidates: matched,
            generatedAt: now
        )
    }

    private func matches(_ offer: ZeroCostOffer, query raw: String) -> Bool {
        let query = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return true }
        let digits = NumberTools.digits(query)
        if let nationalNumber = offer.nationalNumber, !digits.isEmpty,
           NumberTools.digits(nationalNumber).contains(digits) {
            return true
        }
        return offer.provider.lowercased().contains(query)
            || offer.network.lowercased().contains(query)
            || offer.notes.lowercased().contains(query)
    }
}
