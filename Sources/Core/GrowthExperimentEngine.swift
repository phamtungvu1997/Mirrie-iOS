import Foundation
#if canImport(SwiftUI)
import Observation
#endif

/// Paywall experiment variants inspired by Jake Castillo (@jakecastilloooo, Cal AI co-founder & COO),
/// whose team ran ~4 paywall experiments/week optimizing Annual Proceeds per User.
enum PaywallVariant: String, Codable, CaseIterable, Identifiable, Sendable {
    /// Organic default: transparent 7-day trial timeline (Today -> Day 5 reminder -> Day 7 charge).
    case trialTimeline7Day
    /// Paid-traffic variant: tighter 3-day trial timeline for faster CAC payback.
    case hardPaywall3DayTrial
    /// Annual-first value anchor highlighting monthly equivalent & clash-protection ROI.
    case annualAnchor

    var id: String { rawValue }

    var trialDays: Int {
        switch self {
        case .trialTimeline7Day: return 7
        case .hardPaywall3DayTrial: return 3
        case .annualAnchor: return 7
        }
    }

    var reminderDay: Int {
        switch self {
        case .trialTimeline7Day: return 5
        case .hardPaywall3DayTrial: return 2
        case .annualAnchor: return 5
        }
    }

    var headline: String {
        switch self {
        case .trialTimeline7Day:
            return "How your 7-day free trial works"
        case .hardPaywall3DayTrial:
            return "Try Mirrie Pro free for 3 days"
        case .annualAnchor:
            return "Protect your barrier all year"
        }
    }

    var ctaTitle: String {
        switch self {
        case .trialTimeline7Day:
            return "Start My 7-Day Free Trial"
        case .hardPaywall3DayTrial:
            return "Start My 3-Day Free Trial"
        case .annualAnchor:
            return "Unlock Mirrie Pro · 7 Days Free"
        }
    }

    var trialBadge: String {
        switch self {
        case .trialTimeline7Day: return "7 days free"
        case .hardPaywall3DayTrial: return "3 days free"
        case .annualAnchor: return "Best value · 7 days free"
        }
    }
}

/// Snapshot of acquisition-to-monetization funnel metrics.
struct GrowthFunnelMetrics: Codable, Equatable, Sendable {
    var installs: Int = 0
    var onboardingStepsCompleted: Int = 0
    var ahaScansCompleted: Int = 0
    var paywallViews: Int = 0
    var trialsStarted: Int = 0
    var annualSubscriptions: Int = 0
    var monthlySubscriptions: Int = 0
    var welcomeOffersClaimed: Int = 0
    var freeScansUsed: Int = 0

    /// Target benchmark from Jake Castillo's consumer-app playbook: >= 75%.
    static let targetPaywallViewRate: Double = 0.75
    /// Target benchmark from Jake Castillo's consumer-app playbook: >= 10%.
    static let targetPaywallConversionRate: Double = 0.10
    /// Number of free "Aha!" scans allowed before disciplined hard-paywall gating.
    static let freeAhaScanAllowance: Int = 1

    /// Share of installs that reach the paywall.
    var paywallViewRate: Double {
        guard installs > 0 else { return 0 }
        return min(1.0, Double(paywallViews) / Double(installs))
    }

    /// Share of paywall views that convert to a trial or subscription.
    var paywallConversionRate: Double {
        guard paywallViews > 0 else { return 0 }
        let conversions = trialsStarted + annualSubscriptions + monthlySubscriptions + welcomeOffersClaimed
        return min(1.0, Double(conversions) / Double(paywallViews))
    }

    /// Jake Castillo's #1 north-star metric: net Annual Proceeds per User (never optimize conversion rate alone).
    /// Accounts for Apple Small Business Program net proceeds (85%), trial-to-paid conversion (55% default),
    /// annual ($59.99), welcome annual ($35.99), and monthly ($12.99 x 3.2 avg retained months).
    func estimatedAnnualProceedsPerUser(
        annualPrice: Double = 59.99,
        welcomeAnnualPrice: Double = 35.99,
        monthlyPrice: Double = 12.99,
        averageMonthlyRetentionMonths: Double = 3.2,
        trialToPaidRate: Double = 0.55,
        appleProceedsShare: Double = 0.85
    ) -> Double {
        guard installs > 0 else { return 0 }
        let grossAnnual = Double(annualSubscriptions) * annualPrice
        let grossTrials = Double(trialsStarted) * annualPrice * trialToPaidRate
        let grossWelcome = Double(welcomeOffersClaimed) * welcomeAnnualPrice
        let grossMonthly = Double(monthlySubscriptions) * monthlyPrice * averageMonthlyRetentionMonths
        let totalNetProceeds = (grossAnnual + grossTrials + grossWelcome + grossMonthly) * appleProceedsShare
        return totalNetProceeds / Double(installs)
    }

    var meetsViewRateBenchmark: Bool {
        paywallViewRate >= Self.targetPaywallViewRate
    }

    var meetsConversionBenchmark: Bool {
        paywallConversionRate >= Self.targetPaywallConversionRate
    }
}

/// Pure Foundation growth experimentation & funnel engine (Linux-testable, Swift 6 Sendable).
struct GrowthExperimentEngine: Sendable {
    var activeVariant: PaywallVariant
    var metrics: GrowthFunnelMetrics

    init(activeVariant: PaywallVariant = .trialTimeline7Day, metrics: GrowthFunnelMetrics = GrowthFunnelMetrics()) {
        self.activeVariant = activeVariant
        self.metrics = metrics
    }

    mutating func selectVariant(_ variant: PaywallVariant) {
        activeVariant = variant
    }

    mutating func recordInstall() {
        metrics.installs += 1
    }

    mutating func recordOnboardingStep() {
        metrics.onboardingStepsCompleted += 1
    }

    mutating func recordAhaScan() {
        metrics.ahaScansCompleted += 1
        metrics.freeScansUsed += 1
    }

    mutating func recordPaywallView() {
        metrics.paywallViews += 1
    }

    mutating func recordTrialStart() {
        metrics.trialsStarted += 1
    }

    mutating func recordAnnualPurchase() {
        metrics.annualSubscriptions += 1
    }

    mutating func recordMonthlyPurchase() {
        metrics.monthlySubscriptions += 1
    }

    mutating func recordWelcomeOfferClaimed() {
        metrics.welcomeOffersClaimed += 1
    }

    mutating func recordScanAttempt(isPro: Bool) -> Bool {
        guard canPerformScan(isPro: isPro) else { return false }
        if !isPro {
            metrics.freeScansUsed += 1
        }
        return true
    }

    /// Disciplined hard-paywall gating: users get 1 unforgettable onboarding "Aha!" scan,
    /// then Pro is required for unlimited shelf scans & clash checks.
    func canPerformScan(isPro: Bool) -> Bool {
        if isPro { return true }
        return metrics.freeScansUsed < GrowthFunnelMetrics.freeAhaScanAllowance
    }
}

#if canImport(SwiftUI)
/// Main-actor SwiftUI environment wrapper persisting variant & funnel metrics in UserDefaults.
@MainActor
@Observable
final class GrowthFunnelTracker {
    private static let variantKey = "mirrie.growth.paywallVariant.v1"
    private static let metricsKey = "mirrie.growth.funnelMetrics.v1"

    private let defaults: UserDefaults
    private(set) var engine: GrowthExperimentEngine

    var activeVariant: PaywallVariant { engine.activeVariant }
    var metrics: GrowthFunnelMetrics { engine.metrics }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let variant = defaults.string(forKey: Self.variantKey).flatMap(PaywallVariant.init(rawValue:)) ?? .trialTimeline7Day
        var loadedMetrics = GrowthFunnelMetrics()
        if let data = defaults.data(forKey: Self.metricsKey),
           let decoded = try? JSONDecoder().decode(GrowthFunnelMetrics.self, from: data) {
            loadedMetrics = decoded
        }
        var eng = GrowthExperimentEngine(activeVariant: variant, metrics: loadedMetrics)
        if eng.metrics.installs == 0 {
            eng.recordInstall()
        }
        self.engine = eng
        persist()
    }

    func selectVariant(_ variant: PaywallVariant) {
        engine.selectVariant(variant)
        persist()
    }

    func recordOnboardingStep() {
        engine.recordOnboardingStep()
        persist()
    }

    func recordAhaScan() {
        engine.recordAhaScan()
        persist()
    }

    func recordPaywallView() {
        engine.recordPaywallView()
        persist()
    }

    func recordPurchase(productID: String, hasTrial: Bool) {
        switch productID {
        case StoreKitManager.ProductID.welcomeAnnual:
            engine.recordWelcomeOfferClaimed()
        case StoreKitManager.ProductID.monthly:
            engine.recordMonthlyPurchase()
        default:
            if hasTrial {
                engine.recordTrialStart()
            } else {
                engine.recordAnnualPurchase()
            }
        }
        persist()
    }

    func canPerformScan(isPro: Bool) -> Bool {
        if LaunchConfiguration.isAnyUIVerifyMode { return true }
        return engine.canPerformScan(isPro: isPro)
    }

    func consumeScanAllowanceIfNeeded(isPro: Bool) -> Bool {
        if LaunchConfiguration.isAnyUIVerifyMode { return true }
        let allowed = engine.recordScanAttempt(isPro: isPro)
        persist()
        return allowed
    }

    private func persist() {
        defaults.set(engine.activeVariant.rawValue, forKey: Self.variantKey)
        if let data = try? JSONEncoder().encode(engine.metrics) {
            defaults.set(data, forKey: Self.metricsKey)
        }
    }
}
#endif
