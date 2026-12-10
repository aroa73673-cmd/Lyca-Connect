import XCTest
@testable import VIPNumberFinder

final class NumberToolsTests: XCTestCase {
    func testNormalizesUKMobileFormats() {
        XCTAssertEqual(NumberTools.normalizeUKMobile("07962 848777"), "07962848777")
        XCTAssertEqual(NumberTools.normalizeUKMobile("+44 7962 848777"), "07962848777")
        XCTAssertEqual(NumberTools.normalizeUKMobile("0044 7962 848777"), "07962848777")
        XCTAssertEqual(NumberTools.normalizeUKMobile("447962848777"), "07962848777")
        XCTAssertNil(NumberTools.normalizeUKMobile("020 7946 0958"))
        XCTAssertNil(NumberTools.normalizeUKMobile("123"))
    }

    func testDisplayAndE164() {
        XCTAssertEqual(NumberTools.displayUKMobile("07962848777"), "07962 848777")
        XCTAssertEqual(NumberTools.e164UKMobile("07962848777"), "+447962848777")
        XCTAssertNil(NumberTools.e164UKMobile("12345"))
    }

    func testPatternHighlightsRepeatedAndSequence() {
        let repeated = NumberTools.patternHighlights("07977777777")
        XCTAssertTrue(repeated.contains { $0.contains("Repeated") })
        let sequence = NumberTools.patternHighlights("07123456789")
        XCTAssertTrue(sequence.contains("Sequence ending"))
        XCTAssertGreaterThan(NumberTools.patternScore("07977777777"), NumberTools.patternScore("07123456700"))
    }

    func testQueryMatching() {
        let offer = NumberOffer(
            id: "test|07962848777", sourceId: "test", sourceName: "Test Source",
            kind: .individualNumber, number: "07962848777", title: "Gold number",
            network: "Vodafone", price: 100, priceDisplay: "£100", isAvailable: true,
            eSIMStatus: .advertisedByProvider, voiceAndSMS: true, portabilityNote: "",
            listingURL: URL(string: "https://example.com")!, fetchedAt: Date(),
            patternTags: ["Repeated 7s"], sourceNote: nil
        )
        XCTAssertTrue(offer.matches(query: "777"))
        XCTAssertTrue(offer.matches(query: "7962"))
        XCTAssertTrue(offer.matches(query: "vodafone"))
        XCTAssertFalse(offer.matches(query: "999"))
        XCTAssertTrue(offer.matches(query: ""))
    }
}
