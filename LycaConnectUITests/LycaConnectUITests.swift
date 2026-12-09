import XCTest

final class LycaConnectUITests: XCTestCase {
    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments.append("--uitest-reset")
    }

    func testLaunchShowsOnboarding() {
        app.launch()
        // Onboarding first page is shown on a fresh launch.
        XCTAssertTrue(app.buttons["Skip"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Your network, at a glance"].exists)
    }

    func testSkipOnboardingRevealsFiveTabs() {
        app.launch()
        app.buttons["Skip"].tap()
        XCTAssertTrue(app.tabBars.buttons["Home"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.tabBars.buttons["Hotspot"].exists)
        XCTAssertTrue(app.tabBars.buttons["Analytics"].exists)
        XCTAssertTrue(app.tabBars.buttons["Lab"].exists)
        XCTAssertTrue(app.tabBars.buttons["More"].exists)
    }

    func testAllTabsAreTappable() {
        app.launch()
        app.buttons["Skip"].tap()
        for tab in ["Home", "Hotspot", "Analytics", "Lab", "More"] {
            app.tabBars.buttons[tab].tap()
            XCTAssertTrue(app.tabBars.buttons[tab].isSelected || app.tabBars.buttons[tab].exists)
        }
    }

    func testHotspotShowsHonestState() {
        app.launch()
        app.buttons["Skip"].tap()
        app.tabBars.buttons["Hotspot"].tap()
        XCTAssertTrue(app.staticTexts["Not available on iOS"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Open Settings"].exists)
    }

    func testNetworkLabShowsNoTestYet() {
        app.launch()
        app.buttons["Skip"].tap()
        app.tabBars.buttons["Lab"].tap()
        XCTAssertTrue(app.staticTexts["No tests yet. Results are stored on this device only."].waitForExistence(timeout: 5))
    }

    func testAboutShowsDisclaimer() {
        app.launch()
        app.buttons["Skip"].tap()
        app.tabBars.buttons["More"].tap()
        app.staticTexts["About"].tap()
        let disclaimer = "Lyca Connect is an independent private network utility. It is not affiliated with or endorsed by Lyca Mobile."
        XCTAssertTrue(app.staticTexts[disclaimer].waitForExistence(timeout: 5))
    }
}
