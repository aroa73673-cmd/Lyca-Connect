import Foundation

struct ProviderVerificationService: Sendable {
    let evidenceRepository: ProviderEvidenceRepository
    let engine: ZeroCostEligibilityEngine

    init(
        evidenceRepository: ProviderEvidenceRepository = .shared,
        engine: ZeroCostEligibilityEngine = ZeroCostEligibilityEngine()
    ) {
        self.evidenceRepository = evidenceRepository
        self.engine = engine
    }

    func verifyAll(now: Date = Date()) -> [ProviderVerificationResult] {
        evidenceRepository.currentEvidence(now: now).map { evidence in
            ProviderVerificationResult(id: evidence.id, evidence: evidence, verifiedAt: now)
        }
    }

    func pendingCandidates() -> [ZeroCostOffer] {
        evidenceRepository.candidateOffers
    }

    func qualifyingOffers(from offers: [ZeroCostOffer], now: Date = Date()) -> [ZeroCostOffer] {
        var seen = Set<String>()
        var qualified: [ZeroCostOffer] = []
        for offer in offers where offer.status == .verifiedFree && engine.isQualifying(offer, now: now) {
            if seen.insert(offer.id).inserted {
                qualified.append(offer)
            }
        }
        return qualified.sorted { $0.verifiedAt > $1.verifiedAt }
    }
}
