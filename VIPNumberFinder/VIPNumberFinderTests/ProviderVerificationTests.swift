import XCTest
@testable import VIPNumberFinder

final class ProviderVerificationTests: XCTestCase {
    private let now = TestFixtures.now

    func testDefaultRegisterHasNoVerifiedFreeProvider() {
        let register = ProviderEvidenceRepository.defaultRegister
        XCTAssertEqual(register.count, 9)
        XCTAssertTrue(register.allSatisfy { $0.status != .verifiedFree })
        XCTAssertEqual(register.filter { $0.status == .rejected }.count, 8)
        XCTAssertEqual(register.filter { $0.status == .conditional }.count, 1)
        XCTAssertTrue(ProviderEvidenceRepository.shared.candidateOffers.isEmpty)
    }

    func testConditionalEvidenceExpiresAfterFreshnessWindow() {
        let repository = ProviderEvidenceRepository(register: [
            TestFixtures.evidence(status: .conditional),
            TestFixtures.evidence(id: "rejected", status: .rejected)
        ])
        let later = now.addingTimeInterval(ZeroCostEligibilityEngine.freshnessWindow + 86_400)
        let current = repository.currentEvidence(now: later)
        XCTAssertEqual(current[0].status, .expired)
        XCTAssertEqual(current[1].status, .rejected)
    }

    func testPaidClaimIsRemovedEvenWhenProviderSaysVerifiedFree() {
        let service = ProviderVerificationService()
        let paid = TestFixtures.offer(id: "paid", status: .verifiedFree, requiresTopUpOrPlan: true)
        let qualified = service.qualifyingOffers(from: [paid], now: now)
        XCTAssertTrue(qualified.isEmpty)
    }

    func testConditionalOfferIsNotListed() {
        let service = ProviderVerificationService()
        let conditional = TestFixtures.offer(id: "conditional", status: .conditional)
        XCTAssertTrue(service.qualifyingOffers(from: [conditional], now: now).isEmpty)
    }

    func testQualifiedOfferPassesThroughVerification() {
        let service = ProviderVerificationService()
        let qualified = service.qualifyingOffers(from: [TestFixtures.offer()], now: now)
        XCTAssertEqual(qualified.count, 1)
        XCTAssertEqual(qualified.first?.status, .verifiedFree)
    }

    func testDiscoveryReturnsEvidenceAndNoInventedInventory() async {
        let service = NumberDiscoveryService()
        let report = await service.discover(now: now)
        XCTAssertEqual(report.evidence.count, 9)
        XCTAssertTrue(report.candidates.isEmpty)
        XCTAssertEqual(report.generatedAt, now)
    }
}
