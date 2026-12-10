import XCTest
@testable import VIPNumberFinder

final class OnePMobileParserTests: XCTestCase {
    private let html = """
    <html><body>
    <h2>Gold+ numbers - &pound;100</h2>
    <ul>
      <li><a href="basket?gn=1560053" numchars=5>07962<br/>848777</a></li>
      <li><a href="basket?gn=1560054" numchars=5>07962<br/>848777</a></li>
    </ul>
    <h2>Gold+ numbers - &pound;250</h2>
    <ul>
      <li><a href="basket?gn=1560099">07888<br/>111222</a></li>
    </ul>
    </body></html>
    """

    func testParsesTiersNumbersAndLinks() {
        let offers = OnePMobileParser.parse(html: html)
        XCTAssertEqual(offers.count, 2)
        XCTAssertEqual(offers[0].number, "07962848777")
        XCTAssertEqual(offers[0].price, 100)
        XCTAssertEqual(offers[0].priceDisplay, "£100")
        XCTAssertEqual(offers[0].listingURL.absoluteString, "https://www.1pmobile.com/basket?gn=1560053")
        XCTAssertEqual(offers[0].eSIMStatus, .checkWithProvider)
        XCTAssertTrue(offers[0].isAvailable)
        XCTAssertEqual(offers[1].number, "07888111222")
        XCTAssertEqual(offers[1].price, 250)
    }

    func testDeduplicatesRepeatedNumbers() {
        let duplicated = """
        <h2>Gold+ numbers - &pound;100</h2>
        <li><a href="basket?gn=1">07962<br/>848777</a></li>
        <li><a href="basket?gn=2">07962<br/>848777</a></li>
        """
        XCTAssertEqual(OnePMobileParser.parse(html: duplicated).count, 1)
    }

    func testGenericHeadingDoesNotSetTierPrice() {
        let generic = """
        <h2>Choose your memorable mobile number from just &pound;10</h2>
        <li><a href="basket?gn=1">07962<br/>848777</a></li>
        """
        let offers = OnePMobileParser.parse(html: generic)
        XCTAssertEqual(offers.count, 1)
        XCTAssertNil(offers[0].price)
        XCTAssertEqual(offers[0].priceDisplay, "Price shown at checkout")
    }

    func testPriceParserHandlesPoundEntityAndSymbol() {
        XCTAssertEqual(OnePMobileParser.price(in: "Gold numbers &pound;1,200"), 1200)
        XCTAssertEqual(OnePMobileParser.price(in: "Gold numbers - &pound;1200"), 1200)
        XCTAssertEqual(OnePMobileParser.price(in: "Gold - £99.50"), 99.5)
    }
}
