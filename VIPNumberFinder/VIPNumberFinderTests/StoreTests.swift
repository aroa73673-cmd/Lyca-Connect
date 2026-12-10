import XCTest
@testable import VIPNumberFinder

@MainActor
final class StoreTests: XCTestCase {
    func testSavedNumberPersistsAcrossStoreInstances() {
        let suiteName = "saved-store-tests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let first = SavedNumberStore(defaults: defaults)
        XCTAssertTrue(first.toggle(TestFixtures.offer(id: "persisted", verifiedAt: Date())))
        XCTAssertEqual(first.saved.count, 1)

        let second = SavedNumberStore(defaults: defaults)
        XCTAssertEqual(second.saved.count, 1)
        XCTAssertEqual(second.saved.first?.offer.id, "persisted")

        second.remove(id: "persisted")
        XCTAssertTrue(second.saved.isEmpty)
        XCTAssertTrue(SavedNumberStore(defaults: defaults).saved.isEmpty)
    }

    func testSearchHistoryDeduplicatesAndCaps() {
        let suiteName = "history-store-tests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let history = SearchHistoryStore(defaults: defaults)
        history.record("mirror")
        history.record("1111")
        history.record("mirror")
        XCTAssertEqual(history.history.count, 2)
        XCTAssertEqual(history.history.first?.query, "mirror")

        for index in 0..<30 {
            history.record("query\(index)")
        }
        XCTAssertEqual(history.history.count, 20)

        history.clear()
        XCTAssertTrue(history.history.isEmpty)
        XCTAssertTrue(SearchHistoryStore(defaults: defaults).history.isEmpty)
    }

    func testShortSearchQueriesAreIgnored() {
        let suiteName = "short-history-tests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let history = SearchHistoryStore(defaults: defaults)
        history.record("a")
        history.record("  ")
        XCTAssertTrue(history.history.isEmpty)
    }
}
