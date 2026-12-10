import XCTest
@testable import VIPNumberFinder

final class StoreTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suiteName: String!

    override func setUp() {
        super.setUp()
        suiteName = "vipfinder.tests." + UUID().uuidString
        defaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        suiteName = nil
        super.tearDown()
    }

    private func offer(id: String) -> NumberOffer {
        NumberOffer(
            id: id, sourceId: "numbersmarket", sourceName: "NumbersMarket",
            kind: .individualNumber, number: "07962848777", title: "Gold",
            network: "EE", price: 100, priceDisplay: "£100", isAvailable: true,
            eSIMStatus: .advertisedByProvider, voiceAndSMS: true, portabilityNote: "",
            listingURL: URL(string: "https://example.com")!, fetchedAt: Date(),
            patternTags: [], sourceNote: nil
        )
    }

    @MainActor
    func testSavedOffersToggleAndPersist() {
        let store = SavedOffersStore(defaults: defaults)
        let item = offer(id: "numbersmarket|1")
        store.toggle(item)
        XCTAssertTrue(store.isSaved(item))
        XCTAssertEqual(store.saved.count, 1)

        let reloaded = SavedOffersStore(defaults: defaults)
        XCTAssertTrue(reloaded.isSaved(item))

        store.toggle(item)
        XCTAssertFalse(store.isSaved(item))
        XCTAssertTrue(SavedOffersStore(defaults: defaults).saved.isEmpty)
    }

    @MainActor
    func testSearchHistoryDeduplicatesAndCaps() {
        let store = SearchHistoryStore(defaults: defaults)
        for i in 0..<25 { store.record("query \(i)") }
        XCTAssertEqual(store.history.count, 20)
        XCTAssertEqual(store.history.first?.query, "query 24")

        store.record("query 10")
        XCTAssertEqual(store.history.first?.query, "query 10")
        XCTAssertEqual(store.history.filter { $0.query == "query 10" }.count, 1)
        XCTAssertEqual(store.history.count, 20)

        store.clear()
        XCTAssertTrue(store.history.isEmpty)
    }
}
