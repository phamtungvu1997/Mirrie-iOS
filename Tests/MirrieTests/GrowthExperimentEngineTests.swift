import XCTest
@testable import Mirrie

final class GrowthExperimentEngineTests: XCTestCase {
    func testDefaultVariantAndSwitching() {
        var engine = GrowthExperimentEngine()
        XCTAssertEqual(engine.activeVariant, .trialTimeline7Day)
        XCTAssertEqual(engine.activeVariant.trialDays, 7)
        XCTAssertEqual(engine.activeVariant.reminderDay, 5)

        engine.selectVariant(.hardPaywall3DayTrial)
        XCTAssertEqual(engine.activeVariant, .hardPaywall3DayTrial)
        XCTAssertEqual(engine.activeVariant.trialDays, 3)
        XCTAssertEqual(engine.activeVariant.reminderDay, 2)

        engine.selectVariant(.annualAnchor)
        XCTAssertEqual(engine.activeVariant, .annualAnchor)
        XCTAssertEqual(engine.activeVariant.trialDays, 7)
    }

    func testFunnelKPIsAndBenchmarks() {
        var engine = GrowthExperimentEngine()
        for _ in 0..<100 { engine.recordInstall() }
        for _ in 0..<80 { engine.recordPaywallView() }
        for _ in 0..<6 { engine.recordTrialStart() }
        for _ in 0..<3 { engine.recordAnnualPurchase() }
        for _ in 0..<1 { engine.recordWelcomeOfferClaimed() }

        XCTAssertEqual(engine.metrics.paywallViewRate, 0.80, accuracy: 0.0001)
        XCTAssertTrue(engine.metrics.meetsViewRateBenchmark)

        // 10 conversions out of 80 paywall views = 12.5% (>= 10% benchmark)
        XCTAssertEqual(engine.metrics.paywallConversionRate, 0.125, accuracy: 0.0001)
        XCTAssertTrue(engine.metrics.meetsConversionBenchmark)

        // Annual proceeds per user: ((3 * 59.99) + (6 * 59.99 * 0.55) + (1 * 35.99)) * 0.85 / 100
        let expected = ((3.0 * 59.99) + (6.0 * 59.99 * 0.55) + 35.99) * 0.85 / 100.0
        XCTAssertEqual(engine.metrics.estimatedAnnualProceedsPerUser(), expected, accuracy: 0.001)
        XCTAssertGreaterThan(engine.metrics.estimatedAnnualProceedsPerUser(), 3.0)
    }

    func testZeroInstallsHandlesDivisionSafely() {
        let engine = GrowthExperimentEngine()
        XCTAssertEqual(engine.metrics.paywallViewRate, 0)
        XCTAssertEqual(engine.metrics.paywallConversionRate, 0)
        XCTAssertEqual(engine.metrics.estimatedAnnualProceedsPerUser(), 0)
        XCTAssertFalse(engine.metrics.meetsViewRateBenchmark)
        XCTAssertFalse(engine.metrics.meetsConversionBenchmark)
    }

    func testHardPaywallScanGatingAfterOnboardingAhaScan() {
        var engine = GrowthExperimentEngine()
        XCTAssertTrue(engine.canPerformScan(isPro: false))

        // First free scan happens during onboarding Aha! demo
        engine.recordAhaScan()
        XCTAssertEqual(engine.metrics.ahaScansCompleted, 1)
        XCTAssertEqual(engine.metrics.freeScansUsed, 1)

        // Second scan for non-Pro user is gated by hard paywall
        XCTAssertFalse(engine.canPerformScan(isPro: false))
        XCTAssertFalse(engine.recordScanAttempt(isPro: false))

        // Pro users always get unlimited scans
        XCTAssertTrue(engine.canPerformScan(isPro: true))
        XCTAssertTrue(engine.recordScanAttempt(isPro: true))
    }

    func testAnnualProceedsFavorsAnnualOverMonthlyAtSameConversion() {
        var annualEngine = GrowthExperimentEngine()
        var monthlyEngine = GrowthExperimentEngine()
        for _ in 0..<10 {
            annualEngine.recordInstall()
            monthlyEngine.recordInstall()
            annualEngine.recordPaywallView()
            monthlyEngine.recordPaywallView()
        }
        annualEngine.recordAnnualPurchase()
        monthlyEngine.recordMonthlyPurchase()

        XCTAssertEqual(annualEngine.metrics.paywallConversionRate, monthlyEngine.metrics.paywallConversionRate, accuracy: 0.0001)
        XCTAssertGreaterThan(
            annualEngine.metrics.estimatedAnnualProceedsPerUser(),
            monthlyEngine.metrics.estimatedAnnualProceedsPerUser()
        )
    }
}
