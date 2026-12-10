import XCTest
@testable import VIPNumberFinder

private enum FixtureError: LocalizedError {
    case offline

    var errorDescription: String? { "The evidence refresh is offline." }
}

private actor FailureState {
    private var failing = true

    func shouldFail() -> Bool { failing }
    func recover() { failing = false }
}

@MainActor
final class RepositoryRegressionTests: XCTestCase {
    private let now = TestFixtures.now

    func testPaidOfferClaimingVerifiedFreeNeverAppears() async {
        let paid = TestFixtures.offer(
            id: "paid-claim",
            status: .verifiedFree,
            totalCostIsZero: true,
            requiresTopUpOrPlan: true
        )
        let report = DiscoveryReport(query: "", evidence: [], candidates: [paid], generatedAt: now)
        let repository = NumberOfferRepository(discover: { _, _ in report })
        await repository.refresh(now: now)
        XCTAssertTrue(repository.qualifyingOffers.isEmpty)
        XCTAssertEqual(repository.qualifyingCount, 0)
    }

    func testConditionalOfferNeverAppearsInResults() async {
        let conditional = TestFixtures.offer(id: "conditional", status: .conditional)
        let report = DiscoveryReport(query: "", evidence: [], candidates: [conditional], generatedAt: now)
        let repository = NumberOfferRepository(discover: { _, _ in report })
        await repository.refresh(now: now)
        XCTAssertTrue(repository.qualifyingOffers.isEmpty)
    }

    func testQualifiedOfferAppearsExactlyOnce() async {
        let qualified = TestFixtures.offer(id: "qualified")
        let report = DiscoveryReport(
            query: "",
            evidence: [],
            candidates: [qualified, qualified],
            generatedAt: now
        )
        let repository = NumberOfferRepository(discover: { _, _ in report })
        await repository.refresh(now: now)
        XCTAssertEqual(repository.qualifyingOffers.count, 1)
        XCTAssertEqual(repository.qualifyingOffers.first?.displayNumber, "07700 900123")
        XCTAssertNil(repository.errorMessage)
        XCTAssertTrue(repository.hasLoaded)
    }

    func testOfflineRefreshThenRecovery() async {
        let state = FailureState()
        let qualified = TestFixtures.offer(id: "recovered")
        let report = DiscoveryReport(query: "", evidence: [], candidates: [qualified], generatedAt: now)
        let repository = NumberOfferRepository(discover: { _, _ in
            if await state.shouldFail() { throw FixtureError.offline }
            return report
        })

        await repository.refresh(now: now)
        XCTAssertNotNil(repository.errorMessage)
        XCTAssertTrue(repository.qualifyingOffers.isEmpty)

        await state.recover()
        await repository.refresh(now: now)
        XCTAssertNil(repository.errorMessage)
        XCTAssertEqual(repository.qualifyingOffers.count, 1)
    }

    func testQualifiedOfferCanBeSavedButPaidOfferCannot() async {
        let suiteName = "repository-tests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let store = SavedNumberStore(defaults: defaults)

        XCTAssertFalse(store.toggle(TestFixtures.offer(requiresTopUpOrPlan: true)))
        XCTAssertTrue(store.saved.isEmpty)

        XCTAssertTrue(store.toggle(TestFixtures.offer(id: "saved", verifiedAt: Date())))
        XCTAssertEqual(store.saved.count, 1)
        XCTAssertTrue(store.isSaved(TestFixtures.offer(id: "saved")))
    }
}
