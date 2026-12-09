import XCTest

final class LycaConnectUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    private func launchApp() {
        app = XCUIApplication()
        app.launchArguments = ["--uitest-reset"]
        app.launch()
        XCTAssertTrue(app.buttons["onboarding.skip"].waitForExistence(timeout: 60),
                      "Onboarding did not appear")
    }

    @MainActor
    private func skipOnboarding() {
        launchApp()
        app.buttons["onboarding.skip"].tap()
        XCTAssertTrue(app.tabBars.buttons["Home"].waitForExistence(timeout: 30),
                      "Main tab bar did not appear")
    }

    @MainActor
    private func reveal(_ element: XCUIElement, maxSwipes: Int = 10) {
        var swipes = 0
        while !(element.exists && element.isHittable) && swipes < maxSwipes {
            app.swipeUp()
            swipes += 1
        }
    }

    @MainActor
    func testLaunchShowsOnboarding() {
        launchApp()
        XCTAssertTrue(app.staticTexts["Your network, at a glance"].waitForExistence(timeout: 10))
    }

    @MainActor
    func testSkipOnboardingRevealsFiveTabs() {
        skipOnboarding()
        XCTAssertTrue(app.tabBars.buttons["Hotspot"].exists)
        XCTAssertTrue(app.tabBars.buttons["Analytics"].exists)
        XCTAssertTrue(app.tabBars.buttons["Lab"].exists)
        XCTAssertTrue(app.tabBars.buttons["More"].exists)
    }

    @MainActor
    func testAllTabsAreTappable() {
        skipOnboarding()
        for tab in ["Home", "Hotspot", "Analytics", "Lab", "More"] {
            let button = app.tabBars.buttons[tab]
            XCTAssertTrue(button.waitForExistence(timeout: 10))
            button.tap()
            XCTAssertTrue(button.isSelected)
        }
    }

    @MainActor
    func testHotspotShowsHonestState() {
        skipOnboarding()
        app.tabBars.buttons["Hotspot"].tap()
        let unavailable = app.descendants(matching: .any)
            .matching(identifier: "unavailable-state")
            .matching(NSPredicate(format: "label CONTAINS %@", "Hotspot status"))
            .firstMatch
        XCTAssertTrue(unavailable.waitForExistence(timeout: 30))
        XCTAssertTrue(app.buttons["Open Settings"].exists)
    }

    @MainActor
    func testNetworkLabShowsNoTestYet() {
        skipOnboarding()
        app.tabBars.buttons["Lab"].tap()
        XCTAssertTrue(app.staticTexts["No tests yet. Results are stored on this device only."].waitForExistence(timeout: 30))
    }

    @MainActor
    func testToolsHubOpensFromSettings() {
        skipOnboarding()
        app.tabBars.buttons["More"].tap()
        let tools = app.descendants(matching: .any)["settings.tools"].firstMatch
        reveal(tools)
        XCTAssertTrue(tools.exists, "Smart Tools row was not found")
        XCTAssertTrue(tools.isHittable, "Smart Tools row was not reachable")
        tools.tap()
        XCTAssertTrue(app.staticTexts["Understand your network"].waitForExistence(timeout: 30),
                      "Smart Tools hub did not appear")
    }

    @MainActor
    func testAboutShowsDisclaimer() {
        skipOnboarding()
        app.tabBars.buttons["More"].tap()
        let about = app.descendants(matching: .any)["settings.about"].firstMatch
        reveal(about)
        XCTAssertTrue(about.exists, "About row was not found")
        XCTAssertTrue(about.isHittable, "About row was not reachable")
        about.tap()
        let disclaimer = "Lyca Connect is an independent private network utility. It is not affiliated with or endorsed by Lyca Mobile."
        XCTAssertTrue(app.staticTexts[disclaimer].waitForExistence(timeout: 30))
    }
}
