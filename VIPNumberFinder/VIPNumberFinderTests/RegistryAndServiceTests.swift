import XCTest
@testable import VIPNumberFinder

final class RegistryAndServiceTests: XCTestCase {
    func testProviderRegistryIsConsistent() {
        let ids = ProviderRegistry.records.map(\.id)
        XCTAssertEqual(Set(ids).count, ids.count)
        XCTAssertEqual(ProviderRegistry.records.filter(\.liveInApp).count, 3)
        XCTAssertEqual(Set(ProviderRegistry.records.filter(\.liveInApp).map(\.id)),
                       ["numbersmarket", "goldnumbers4you", "1pmobile"])
        XCTAssertNotNil(ProviderRegistry.record(for: "lyca"))
        XCTAssertNil(ProviderRegistry.record(for: "unknown"))
    }

    func testLiveSourceCatalogIDs() {
        let ids = SourceCatalog.liveSources().map(\.id)
        XCTAssertEqual(ids, ["numbersmarket", "goldnumbers4you", "1pmobile"])
    }

    func testSearchServiceAggregatesAndReportsFailures() async {
        let offer = NumberOffer(
            id: "mock|1", sourceId: "mock-ok", sourceName: "Mock OK",
            kind: .individualNumber, number: "07962848777", title: "Gold",
            network: "EE", price: 100, priceDisplay: "£100", isAvailable: true,
            eSIMStatus: .checkWithProvider, voiceAndSMS: true, portabilityNote: "",
            listingURL: URL(string: "https://example.com")!, fetchedAt: Date(),
            patternTags: [], sourceNote: nil
        )
        let service = VIPSearchService(sources: [
            StubSource(id: "mock-ok", name: "Mock OK", offers: [offer], error: nil),
            StubSource(id: "mock-fail", name: "Mock Fail", offers: [],
                       error: HTTPError.status(500, "Mock failure"))
        ])
        let runs = await service.search(query: "777")
        XCTAssertEqual(runs.count, 2)
        XCTAssertEqual(runs.first(where: { $0.sourceId == "mock-ok" })?.offers.count, 1)
        XCTAssertNotNil(runs.first(where: { $0.sourceId == "mock-fail" })?.errorMessage)
        XCTAssertEqual(runs.first(where: { $0.sourceId == "mock-fail" })?.offers.count, 0)
    }
}

private struct StubSource: NumberSource {
    let id: String
    let name: String
    let offers: [NumberOffer]
    let error: HTTPError?

    func search(query: String, limit: Int) async throws -> [NumberOffer] {
        if let error { throw error }
        return offers
    }
}
