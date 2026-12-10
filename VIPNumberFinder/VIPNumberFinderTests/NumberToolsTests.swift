import XCTest
@testable import VIPNumberFinder

final class NumberToolsTests: XCTestCase {
    func testNormalizesUKMobileFormats() {
        XCTAssertEqual(NumberTools.normalizeUKMobile("07700 900123"), "07700900123")
        XCTAssertEqual(NumberTools.normalizeUKMobile("+44 7700 900123"), "07700900123")
        XCTAssertEqual(NumberTools.normalizeUKMobile("0044 7700 900123"), "07700900123")
        XCTAssertNil(NumberTools.normalizeUKMobile("020 7946 0000"))
        XCTAssertNil(NumberTools.normalizeUKMobile("not a number"))
    }

    func testDisplaysAndSharesNationalFormat() {
        XCTAssertEqual(NumberTools.displayUKMobile("07700900123"), "07700 900123")
        XCTAssertEqual(NumberTools.e164UKMobile("07700900123"), "+447700900123")
        XCTAssertNil(NumberTools.e164UKMobile("7700900123"))
    }

    func testMaskedExampleNeverContainsFullNumber() {
        let masked = NumberTools.maskedExample("07700900123")
        XCTAssertTrue(masked.contains("•"))
        XCTAssertFalse(NumberTools.isUKMobile(masked))
    }

    func testUnicodeAndEmptyInputAreSafe() {
        XCTAssertNil(NumberTools.normalizeUKMobile(""))
        XCTAssertEqual(NumberTools.digits("07-700-900-123"), "07700900123")
    }
}
