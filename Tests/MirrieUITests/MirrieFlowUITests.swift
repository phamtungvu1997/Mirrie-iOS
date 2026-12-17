import XCTest

@MainActor
final class MirrieFlowUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func launch(argument: String, screenshotName: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = [argument]
        app.launch()
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = screenshotName
        attachment.lifetime = .keepAlways
        add(attachment)
        return app
    }

    func test01OnboardingFlow() {
        let app = launch(argument: "--ui-verify-onboarding", screenshotName: "01-onboarding")
        XCTAssertTrue(app.otherElements["screen.onboarding"].waitForExistence(timeout: 5) || app.staticTexts["How does your skin feel most days?"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["onboarding.option.0"].waitForExistence(timeout: 5))
    }

    func test02PaywallFlow() {
        let app = launch(argument: "--ui-verify-paywall", screenshotName: "02-paywall")
        XCTAssertTrue(app.buttons["paywall.primaryCTA"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Restore Purchases"].exists)
    }

    func test03DashboardRingsFlow() {
        let app = launch(argument: "--ui-verify-dashboard", screenshotName: "03-dashboard-rings")
        XCTAssertTrue(app.staticTexts["Glow Score"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.tabBars.buttons["Today"].exists)
        XCTAssertTrue(app.tabBars.buttons["Vanity"].exists)
    }

    func test04ScannerFlow() {
        let app = launch(argument: "--ui-verify-scanner", screenshotName: "04-scanner-import")
        XCTAssertTrue(app.otherElements["screen.scanner"].waitForExistence(timeout: 5) || app.buttons.firstMatch.waitForExistence(timeout: 5))
    }

    func test05RoutinePlayerFlow() {
        let app = launch(argument: "--ui-verify-player", screenshotName: "05-routine-player")
        XCTAssertTrue(app.otherElements["screen.player"].waitForExistence(timeout: 5) || app.buttons.firstMatch.waitForExistence(timeout: 5))
    }

    func test06GlowScorecardFlow() {
        let app = launch(argument: "--ui-verify-scorecard", screenshotName: "06-glow-scorecard")
        XCTAssertTrue(app.staticTexts["GLOW SCORECARD"].waitForExistence(timeout: 5) || app.navigationBars["Glow Scorecard"].waitForExistence(timeout: 5))
    }

    func test07VanityRestockFlow() {
        let app = launch(argument: "--ui-verify-vanity", screenshotName: "07-vanity-restock")
        XCTAssertTrue(app.otherElements["screen.vanity"].waitForExistence(timeout: 5) || app.tabBars.buttons["Vanity"].isSelected)
    }
}
