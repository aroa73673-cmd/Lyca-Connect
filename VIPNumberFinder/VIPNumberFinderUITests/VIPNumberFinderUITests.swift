import XCTest

final class VIPNumberFinderUITests: XCTestCase {
    func testLaunchSearchAndTabs() {
        let app = XCUIApplication()
        app.launchArguments = ["-skipAutoSearch"]
        app.launch()

        let searchField = app.textFields["searchField"]
        XCTAssertTrue(searchField.waitForExistence(timeout: 15))
        XCTAssertTrue(app.buttons["filtersButton"].exists)
        XCTAssertTrue(app.buttons["searchButton"].exists)

        app.buttons["filtersButton"].tap()
        XCTAssertTrue(app.navigationBars["Filters"].waitForExistence(timeout: 5))
        app.buttons["Done"].tap()
        XCTAssertTrue(app.buttons["filtersButton"].waitForExistence(timeout: 5))

        app.tabBars.buttons["Guides"].tap()
        XCTAssertTrue(app.navigationBars["Guides"].waitForExistence(timeout: 5))

        app.tabBars.buttons["More"].tap()
        XCTAssertTrue(app.navigationBars["More"].waitForExistence(timeout: 5))
    }
}
