import XCTest
@testable import VIPNumberFinder

final class SearchFilterTests: XCTestCase {
    private func offer(id: String, source: String = "numbersmarket", price: Double? = 100,
                       available: Bool = true, esim: ESIMStatus = .checkWithProvider) -> NumberOffer {
        NumberOffer(
            id: id, sourceId: source, sourceName: source, kind: .individualNumber,
            number: "07962848777", title: "Gold", network: "EE", price: price,
            priceDisplay: price.map { "£\($0)" } ?? "—", isAvailable: available,
            eSIMStatus: esim, voiceAndSMS: true, portabilityNote: "",
            listingURL: URL(string: "https://example.com")!, fetchedAt: Date(),
            patternTags: [], sourceNote: nil
        )
    }

    func testAvailabilityFilter() {
        var filters = SearchFilters()
        filters.availableOnly = true
        XCTAssertTrue(filters.matches(offer(id: "a", available: true)))
        XCTAssertFalse(filters.matches(offer(id: "b", available: false)))
        filters.availableOnly = false
        XCTAssertTrue(filters.matches(offer(id: "b", available: false)))
    }

    func testPriceFilterAllowsUnpricedOffers() {
        var filters = SearchFilters()
        filters.priceLimitEnabled = true
        filters.maxPrice = 500
        XCTAssertTrue(filters.matches(offer(id: "a", price: 100)))
        XCTAssertFalse(filters.matches(offer(id: "b", price: 900)))
        XCTAssertTrue(filters.matches(offer(id: "c", price: nil)))
    }

    func testESIMAndSourceFilters() {
        var filters = SearchFilters()
        filters.eSIMAdvertisedOnly = true
        XCTAssertTrue(filters.matches(offer(id: "a", esim: .advertisedByProvider)))
        XCTAssertFalse(filters.matches(offer(id: "b", esim: .checkWithProvider)))
        filters.eSIMAdvertisedOnly = false
        filters.enabledSourceIds = ["goldnumbers4you"]
        XCTAssertFalse(filters.matches(offer(id: "c", source: "numbersmarket")))
        XCTAssertTrue(filters.matches(offer(id: "d", source: "goldnumbers4you")))
    }
}
