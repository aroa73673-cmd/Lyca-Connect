import XCTest

@MainActor
final class VIPNumberFinderUITests: XCTestCase {
    func testEmptyStateAndEvidenceRegister() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["appTitle"].waitForExistence(timeout: 20))
        XCTAssertTrue(app.textFields["searchField"].exists)
        XCTAssertTrue(app.buttons["runVerificationButton"].exists)
        XCTAssertTrue(app.staticTexts["emptyStateTitle"].waitForExistence(timeout: 20))
        XCTAssertEqual(app.staticTexts["emptyStateTitle"].label, "No verified-free numbers right now")

        let evidenceLink = app.descendants(matching: .any)["evidenceRegisterLink"].firstMatch
        XCTAssertTrue(evidenceLink.waitForExistence(timeout: 10))
        evidenceLink.tap()
        XCTAssertTrue(app.navigationBars["Provider evidence"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["giffgaff"].waitForExistence(timeout: 10))
    }

    func testTabsAndAccessibility() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.tabBars.buttons["Search"].waitForExistence(timeout: 20))
        XCTAssertTrue(app.tabBars.buttons["Saved"].exists)
        XCTAssertTrue(app.tabBars.buttons["Guides"].exists)
        XCTAssertTrue(app.tabBars.buttons["More"].exists)

        app.tabBars.buttons["Saved"].tap()
        XCTAssertTrue(app.navigationBars["Saved"].waitForExistence(timeout: 10))

        app.tabBars.buttons["Guides"].tap()
        XCTAssertTrue(app.navigationBars["Guides"].waitForExistence(timeout: 10))

        app.tabBars.buttons["More"].tap()
        XCTAssertTrue(app.navigationBars["More"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["Zero-cost policy"].exists)
    }
}
