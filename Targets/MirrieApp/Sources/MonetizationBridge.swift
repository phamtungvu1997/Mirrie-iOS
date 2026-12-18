import Foundation
import MirrieCore
import RevenueCat
import SuperwallKit

public final class LiveMonetizationBridge: MonetizationSDKBridge, @unchecked Sendable {
    private var isConfigured = false

    public init() {}

    @MainActor
    public func configureIfNeeded(revenueCatAPIKey: String, superwallAPIKey: String) {
        guard !isConfigured else { return }
        isConfigured = true

        let rcKey = revenueCatAPIKey.trimmingCharacters(in: .whitespacesAndNewlines)
        if !rcKey.isEmpty && !rcKey.hasPrefix("YOUR_") && !rcKey.contains("$(") {
            Purchases.logLevel = .warn
            Purchases.configure(withAPIKey: rcKey)
        }

        let swKey = superwallAPIKey.trimmingCharacters(in: .whitespacesAndNewlines)
        if !swKey.isEmpty && !swKey.hasPrefix("YOUR_") && !swKey.contains("$(") {
            Superwall.configure(apiKey: swKey)
        }
    }

    @MainActor
    public func registerSuperwallPlacement(
        _ placement: String,
        onPresentNativeFallback: @escaping @MainActor () -> Void
    ) {
        let swKey = (Bundle.main.object(forInfoDictionaryKey: "SUPERWALL_API_KEY") as? String ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if !swKey.isEmpty && !swKey.hasPrefix("YOUR_") && !swKey.contains("$(") {
            Superwall.shared.register(placement: placement)
        } else {
            onPresentNativeFallback()
        }
    }

    @MainActor
    public func logInRevenueCat(appUserID: String) async {
        let rcKey = (Bundle.main.object(forInfoDictionaryKey: "REVENUECAT_IOS_API_KEY") as? String ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !rcKey.isEmpty && !rcKey.hasPrefix("YOUR_") && !rcKey.contains("$(") else { return }
        _ = try? await Purchases.shared.logIn(appUserID)
    }
}
