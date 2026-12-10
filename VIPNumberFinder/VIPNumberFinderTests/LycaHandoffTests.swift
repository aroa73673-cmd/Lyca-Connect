import XCTest
@testable import VIPNumberFinder

final class LycaHandoffTests: XCTestCase {
    private let coordinator = LycaHandoffCoordinator()

    func testSchemeAndStepsAreDeclared() {
        XCTAssertEqual(LycaHandoffCoordinator.schemeURL.absoluteString, "lycaconnect://")
        XCTAssertEqual(coordinator.steps.count, 6)
        XCTAssertEqual(coordinator.steps.map(\.id), [1, 2, 3, 4, 5, 6])
    }

    func testPACGuidanceIsAccurate() {
        XCTAssertEqual(LycaHandoffCoordinator.pacTextNumber, "65075")
        XCTAssertTrue(coordinator.pacInstruction.contains("65075"))
        XCTAssertTrue(coordinator.pacInstruction.contains("30 days"))
    }

    func testReplacementWarningIsExplicit() {
        XCTAssertTrue(coordinator.portingWarning.contains("replaces the existing Lyca number"))
        XCTAssertTrue(coordinator.steps.contains { $0.detail.localizedCaseInsensitiveContains("replaces") })
    }

    func testOfficialLinksUseExpectedHosts() {
        XCTAssertEqual(LycaHandoffCoordinator.officialSwitchingURL.host, "www.ofcom.org.uk")
        XCTAssertEqual(LycaHandoffCoordinator.lycaPortingURL.host, "www.lycamobile.co.uk")
    }

    func testNoAutomaticPortIsClaimed() {
        let allText = coordinator.steps.map { "\($0.title) \($0.detail)" }.joined(separator: " ")
        XCTAssertTrue(allText.localizedCaseInsensitiveContains("does not submit the port"))
    }
}
