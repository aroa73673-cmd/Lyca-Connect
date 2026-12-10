import XCTest
@testable import VIPNumberFinder

final class ZeroCostEligibilityEngineTests: XCTestCase {
    private let engine = ZeroCostEligibilityEngine()
    private let now = TestFixtures.now

    func testCompleteZeroCostOfferQualifies() {
        let decision = engine.decision(for: TestFixtures.offer(), now: now)
        XCTAssertEqual(decision, .qualified)
        XCTAssertTrue(decision.isQualified)
        XCTAssertEqual(decision.status, .verifiedFree)
    }

    func testTopUpOrPlanIsRejected() {
        let decision = engine.decision(for: TestFixtures.offer(requiresTopUpOrPlan: true), now: now)
        XCTAssertEqual(decision.status, .rejected)
        XCTAssertFalse(decision.isQualified)
    }

    func testCardRequirementIsRejected() {
        let decision = engine.decision(for: TestFixtures.offer(requiresCardDetails: true), now: now)
        XCTAssertEqual(decision.status, .rejected)
    }

    func testTrialOnlyIsRejected() {
        let decision = engine.decision(for: TestFixtures.offer(trialOnly: true), now: now)
        XCTAssertEqual(decision.status, .rejected)
    }

    func testPublicSharedAndVoIPAreRejected() {
        XCTAssertEqual(engine.decision(for: TestFixtures.offer(publicOrSharedNumber: true), now: now).status, .rejected)
        XCTAssertEqual(engine.decision(for: TestFixtures.offer(voipOrTemporary: true), now: now).status, .rejected)
    }

    func testUnknownTotalCostIsRejected() {
        let decision = engine.decision(for: TestFixtures.offer(totalCostIsZero: false), now: now)
        XCTAssertEqual(decision.status, .rejected)
    }

    func testConditionalAndUnverifiedNeverQualify() {
        assertStatus(.conditional, for: TestFixtures.offer(status: .conditional))
        assertStatus(.unverified, for: TestFixtures.offer(status: .unverified))
        assertStatus(.rejected, for: TestFixtures.offer(status: .rejected))
        assertStatus(.expired, for: TestFixtures.offer(status: .expired))
    }

    func testStaleVerifiedDateExpires() {
        let stale = now.addingTimeInterval(-(ZeroCostEligibilityEngine.freshnessWindow + 60))
        let decision = engine.decision(for: TestFixtures.offer(verifiedAt: stale), now: now)
        XCTAssertEqual(decision.status, .expired)
    }

    func testMissingNumberOrEvidenceIsUnverified() {
        assertStatus(.unverified, for: TestFixtures.offer(number: nil))
        assertStatus(.unverified, for: TestFixtures.offer(evidenceURLs: []))
    }

    func testFutureVerificationDateIsUnverified() {
        let future = now.addingTimeInterval(3_600)
        assertStatus(.unverified, for: TestFixtures.offer(verifiedAt: future))
    }

    private func assertStatus(_ expected: VerificationStatus, for offer: ZeroCostOffer) {
        XCTAssertEqual(engine.decision(for: offer, now: now).status, expected)
    }
}
