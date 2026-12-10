import XCTest
@testable import VIPNumberFinder

final class NumberPatternEngineTests: XCTestCase {
    private let engine = NumberPatternEngine()

    func testCatalogExamplesAreMaskedAndNeverClaimAvailability() {
        XCTAssertFalse(NumberPatternEngine.catalog.isEmpty)
        for template in NumberPatternEngine.catalog {
            XCTAssertTrue(template.maskedExample.contains("•"), template.maskedExample)
            XCTAssertFalse(NumberTools.isUKMobile(template.maskedExample), template.maskedExample)
        }
        XCTAssertEqual(NumberPatternTemplate.exampleLabel, "Pattern example — not an available number.")
    }

    func testEmptyQueryReturnsFullCatalog() {
        XCTAssertEqual(engine.matches(query: "").count, NumberPatternEngine.catalog.count)
    }

    func testTextQueryFiltersPatterns() {
        let matches = engine.matches(query: "mirror")
        XCTAssertEqual(matches.count, 1)
        XCTAssertEqual(matches.first?.id, "mirror")
    }

    func testDigitSignatureMatchesRepeatedPattern() {
        let matches = engine.matches(query: "111")
        XCTAssertTrue(matches.contains { $0.id == "repeated" })
    }

    func testUnknownQueryReturnsNoPatterns() {
        XCTAssertTrue(engine.matches(query: "zzzz").isEmpty)
    }

    func testHighlightsDetectRepeatedBlock() {
        let highlights = engine.highlights(for: "07700123123")
        XCTAssertTrue(highlights.contains("Repeated block"), "\(highlights)")
    }

    func testInvalidLengthProducesNoHighlights() {
        XCTAssertTrue(engine.highlights(for: "123").isEmpty)
    }
}
