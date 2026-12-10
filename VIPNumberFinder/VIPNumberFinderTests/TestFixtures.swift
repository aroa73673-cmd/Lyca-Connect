import Foundation
@testable import VIPNumberFinder

enum TestFixtures {
    static let now = ProviderEvidenceRepository.utcDate(year: 2026, month: 12, day: 10)
    static let dramaNumber = "07700900123"
    static let officialURL = URL(string: "https://www.example.com/official-terms")!

    static func offer(
        id: String = "fixture-offer",
        number: String? = dramaNumber,
        status: VerificationStatus = .verifiedFree,
        totalCostIsZero: Bool = true,
        requiresTopUpOrPlan: Bool = false,
        requiresCardDetails: Bool = false,
        trialOnly: Bool = false,
        publicOrSharedNumber: Bool = false,
        voipOrTemporary: Bool = false,
        verifiedAt: Date = TestFixtures.now,
        evidenceURLs: [URL] = [TestFixtures.officialURL]
    ) -> ZeroCostOffer {
        ZeroCostOffer(
            id: id,
            nationalNumber: number,
            provider: "Fixture Provider",
            network: "Fixture Network",
            status: status,
            totalCostIsZero: totalCostIsZero,
            requiresTopUpOrPlan: requiresTopUpOrPlan,
            requiresCardDetails: requiresCardDetails,
            trialOnly: trialOnly,
            publicOrSharedNumber: publicOrSharedNumber,
            voipOrTemporary: voipOrTemporary,
            verifiedAt: verifiedAt,
            evidenceURLs: evidenceURLs,
            notes: "Fixture evidence note."
        )
    }

    static func evidence(
        id: String = "fixture-evidence",
        status: VerificationStatus = .verifiedFree,
        checkedOn: Date = TestFixtures.now
    ) -> ProviderEvidence {
        ProviderEvidence(
            id: id,
            provider: "Fixture Provider",
            network: "Fixture Network",
            offerSummary: "Fixture summary.",
            status: status,
            decisionReason: "Fixture reason.",
            evidenceQuote: "Fixture quote.",
            officialURLs: [officialURL],
            checkedOn: checkedOn,
            requiresPaymentToActivate: false,
            requiresTopUpOrPlan: false,
            requiresCardDetails: false,
            trialOnly: false,
            eligibilityRestricted: false,
            publicOrSharedNumber: false,
            voipOrTemporary: false
        )
    }
}
