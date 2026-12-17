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

    func test01OnboardingSplash() {
        let app = launch(argument: "--ui-verify-onboarding", screenshotName: "01-onboarding")
        XCTAssertTrue(app.buttons["onboarding.getStarted"].waitForExistence(timeout: 6))
    }

    func test02PaywallFlow() {
        let app = launch(argument: "--ui-verify-paywall", screenshotName: "05-paywall")
        XCTAssertTrue(app.buttons["paywall.primaryCTA"].waitForExistence(timeout: 6))
        XCTAssertTrue(app.buttons["Restore Purchases"].exists)
    }

    func test03TodayDashboard() {
        let app = launch(argument: "--ui-verify-today", screenshotName: "02-today-3rings")
        XCTAssertTrue(app.buttons["home.startPM"].waitForExistence(timeout: 6))
        XCTAssertTrue(app.buttons["dock.magicPlus"].exists)
    }

    func test04DarkPMPlayer() {
        let app = launch(argument: "--ui-verify-dark-player", screenshotName: "03-dark-pm-player")
        XCTAssertTrue(app.buttons["player.appliedNext"].waitForExistence(timeout: 6))
    }

    func test05GlowReceipt() {
        let app = launch(argument: "--ui-verify-glow-receipt", screenshotName: "04-glow-receipt")
        XCTAssertTrue(app.buttons["completion.done"].waitForExistence(timeout: 6))
    }

    func test06VanityShelf() {
        let app = launch(argument: "--ui-verify-vanity", screenshotName: "07-vanity-shelf")
        XCTAssertTrue(app.buttons["vanity.tab.shelf"].waitForExistence(timeout: 6))
        XCTAssertTrue(app.buttons["vanity.tab.restock"].exists)
    }
}
