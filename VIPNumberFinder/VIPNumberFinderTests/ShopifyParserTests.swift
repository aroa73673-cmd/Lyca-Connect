import XCTest
@testable import VIPNumberFinder

final class ShopifyParserTests: XCTestCase {
    private let json = """
    {"resources":{"results":{"products":[
      {"title":"07884177777","price":"1595.00","url":"/products/07884177777-vodafone-vip-gold-number",
       "available":true,"vendor":"Vodafone","type":"VIP Numbers",
       "tags":["VIP","Gold","Vodafone"],"image":"https://cdn.example.com/a.jpg"},
      {"title":"Gold VIP SIM package","price":"12.99","url":"/products/gold-vip-sim",
       "available":true,"vendor":"EE","type":"Gold numbers","tags":["Gold"],"image":null}
    ]}}}
    """

    private let source = ShopifySource(
        id: "numbersmarket", name: "NumbersMarket",
        baseURL: URL(string: "https://numbersmarket.co.uk")!,
        eSIMStatus: .advertisedByProvider,
        portabilityNote: "PAC portable.",
        sourceNote: "Live listing."
    )

    func testDecodesSuggestResponseAndBuildsOffers() throws {
        let response = try JSONDecoder().decode(ShopifySource.SuggestResponse.self, from: Data(json.utf8))
        let offers = response.resources.results.products.compactMap {
            ShopifySource.makeOffer(product: $0, source: source, fetchedAt: Date())
        }
        XCTAssertEqual(offers.count, 2)
        let individual = try XCTUnwrap(offers.first)
        XCTAssertEqual(individual.number, "07884177777")
        XCTAssertEqual(individual.displayTitle, "07884 177777")
        XCTAssertEqual(individual.kind, .individualNumber)
        XCTAssertEqual(individual.price, 1595)
        XCTAssertEqual(individual.network, "Vodafone")
        XCTAssertTrue(individual.isAvailable)
        XCTAssertEqual(individual.eSIMStatus, .advertisedByProvider)
        XCTAssertEqual(individual.listingURL.absoluteString,
                       "https://numbersmarket.co.uk/products/07884177777-vodafone-vip-gold-number")
        XCTAssertEqual(individual.id, "numbersmarket|07884177777")
        let product = offers[1]
        XCTAssertEqual(product.kind, .providerProduct)
        XCTAssertNil(product.number)
        XCTAssertEqual(product.priceDisplay, "£12.99")
    }

    func testMissingAvailabilityDefaultsToUnconfirmed() throws {
        let itemJSON = """
        {"title":"07884177777","price":"10.00","url":"/products/x","vendor":"EE","tags":[],"image":null}
        """
        let product = try JSONDecoder().decode(ShopifySource.Product.self, from: Data(itemJSON.utf8))
        let offer = try XCTUnwrap(ShopifySource.makeOffer(product: product, source: source, fetchedAt: Date()))
        XCTAssertFalse(offer.isAvailable)
    }
}
