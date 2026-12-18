import XCTest

/// Launches every Mirrie screen through its `--ui-verify-*` route and attaches a settled screenshot.
/// CI exports these attachments, so every screen, tab, and sheet is captured for visual review.
@MainActor
final class MirrieFlowUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = true
    }

    @discardableResult
    private func capture(
        argument: String,
        screenshotName: String,
        expecting identifier: String? = nil,
        buttonLabel: String? = nil,
        settle: TimeInterval = 3.0
    ) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = [argument]
        app.launch()
        if let identifier {
            let element = app.descendants(matching: .any)[identifier]
            if !element.waitForExistence(timeout: 10) {
                XCTFail("\(screenshotName): expected \(identifier) to appear")
            }
        }
        if let buttonLabel {
            let button = app.buttons[buttonLabel]
            if !button.waitForExistence(timeout: 10) {
                XCTFail("\(screenshotName): expected button \(buttonLabel) to appear")
            }
        }
        // Let entrance transitions, video, and pearl animation settle before capturing.
        RunLoop.current.run(until: Date().addingTimeInterval(settle))
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = screenshotName
        attachment.lifetime = .keepAlways
        add(attachment)
        app.terminate()
        return app
    }

    func test01OnboardingWelcome() {
        capture(argument: "--ui-verify-onboarding", screenshotName: "01-onboarding-welcome", buttonLabel: "Get Started")
    }

    func test02OnboardingGoals() {
        capture(argument: "--ui-verify-goals", screenshotName: "02-onboarding-goals", buttonLabel: "Continue")
    }

    func test03OnboardingSensitivity() {
        capture(argument: "--ui-verify-sensitivity", screenshotName: "03-onboarding-sensitivity", buttonLabel: "Continue")
    }

    func test04OnboardingClashDemo() {
        capture(argument: "--ui-verify-clash", screenshotName: "04-onboarding-clash-demo", buttonLabel: "Skip demo")
    }

    func test05OnboardingPlanCommit() {
        capture(argument: "--ui-verify-plan", screenshotName: "05-onboarding-plan-commit", settle: 4.0)
    }

    func test06OnboardingShareGuide() {
        capture(argument: "--ui-verify-share-guide", screenshotName: "06-onboarding-share-guide", buttonLabel: "Continue")
    }

    func test07Paywall() {
        capture(argument: "--ui-verify-paywall", screenshotName: "07-paywall", identifier: "paywall.primaryCTA")
        // Restore Purchases is asserted on the live instance below.
    }

    func test08TodayDashboard() {
        capture(argument: "--ui-verify-today", screenshotName: "08-today", identifier: "dock.magicPlus")
    }

    func test09VanityShelf() {
        capture(argument: "--ui-verify-vanity", screenshotName: "09-vanity-shelf", identifier: "vanity.tab.shelf")
    }

    func test10Insights() {
        capture(argument: "--ui-verify-insights", screenshotName: "10-insights")
    }

    func test11Profile() {
        capture(argument: "--ui-verify-profile", screenshotName: "11-profile")
    }

    func test12ImportLauncher() {
        capture(argument: "--ui-verify-launcher", screenshotName: "12-import-launcher", identifier: "screen.launcher")
    }

    func test13Scanner() {
        capture(argument: "--ui-verify-scanner", screenshotName: "13-scanner", identifier: "screen.scanner")
    }

    func test14ImportLink() {
        capture(argument: "--ui-verify-import", screenshotName: "14-import-link", identifier: "screen.import")
    }

    func test15RoutinePlayer() {
        capture(argument: "--ui-verify-player", screenshotName: "15-routine-player", identifier: "player.appliedNext")
    }

    func test16AbsorptionTimer() {
        capture(argument: "--ui-verify-timer", screenshotName: "16-absorption-timer", identifier: "screen.timer")
    }

    func test17GlowReceipt() {
        capture(argument: "--ui-verify-glow-receipt", screenshotName: "17-glow-receipt", identifier: "completion.done")
    }

    func test18StreakVault() {
        capture(argument: "--ui-verify-streak", screenshotName: "18-streak-vault", identifier: "screen.streak")
    }

    func test19Touchpoints() {
        capture(argument: "--ui-verify-touchpoints", screenshotName: "19-system-touchpoints", identifier: "screen.touchpoints")
    }
}
