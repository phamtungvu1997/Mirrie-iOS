import Foundation

public enum BrandConfig: Sendable {
    public static let appName: String = "Mirrie"
    public static let bundleIdentifier: String = "studio.surface.mirrie"
    public static let appGroupIdentifier: String = "group.studio.surface.mirrie"
    public static let urlScheme: String = "mirrie"
    public static let defaultAPIBaseURL: URL = URL(string: "https://api.mirrie.app")!
    public static let annualProductID: String = "studio.surface.mirrie.pro.annual"
    public static let weeklyProductID: String = "studio.surface.mirrie.pro.weekly"
    public static let onboardingPaywallPlacement: String = "onboarding_hard_paywall"
    public static let privacyURL: URL = URL(string: "https://mirrie.app/privacy")!
    public static let termsURL: URL = URL(string: "https://mirrie.app/terms")!
}
