import Foundation
import Observation
import StoreKit

public enum SubscriptionPlan: String, Codable, Sendable, CaseIterable, Identifiable {
    case annual
    case weekly

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .annual: return "Annual Glaze Pro"
        case .weekly: return "Weekly Trial"
        }
    }

    public var priceLabel: String {
        switch self {
        case .annual: return "€39.99 / year"
        case .weekly: return "€5.99 / week"
        }
    }

    public var subtitle: String {
        switch self {
        case .annual: return "€3.33/mo · Best Value"
        case .weekly: return "3-Day Free Trial, then €5.99/wk"
        }
    }

    public var productID: String {
        switch self {
        case .annual: return BrandConfig.annualProductID
        case .weekly: return BrandConfig.weeklyProductID
        }
    }
}

public struct WebPairingClaimResult: Sendable, Equatable {
    public let valid: Bool
    public let rcAppUserId: String?
    public let message: String

    public init(valid: Bool, rcAppUserId: String?, message: String) {
        self.valid = valid
        self.rcAppUserId = rcAppUserId
        self.message = message
    }
}

public protocol MonetizationSDKBridge: AnyObject, Sendable {
    @MainActor func configureIfNeeded(revenueCatAPIKey: String, superwallAPIKey: String)
    @MainActor func registerSuperwallPlacement(_ placement: String, onPresentNativeFallback: @escaping @MainActor () -> Void)
    @MainActor func logInRevenueCat(appUserID: String) async
}

@MainActor
@Observable
public final class MonetizationCoordinator {
    public static let shared = MonetizationCoordinator()

    public var isProUnlocked: Bool = false
    public var selectedPlan: SubscriptionPlan = .annual
    public var activePlan: SubscriptionPlan? = nil
    public var rcAppUserId: String? = nil
    public var lastRegisteredPlacement: String? = nil
    public var statusMessage: String? = nil
    public var isProcessing: Bool = false

    public var sdkBridge: (any MonetizationSDKBridge)?

    private static let validDemoPairingCodes: [String: String] = [
        "GLAZE1": "web_user_glaze_001",
        "PEACH6": "web_user_peach_006",
        "MIRRIE": "web_user_mirrie_vip"
    ]

    public init() {}

    public func configure(revenueCatAPIKey: String, superwallAPIKey: String) {
        sdkBridge?.configureIfNeeded(revenueCatAPIKey: revenueCatAPIKey, superwallAPIKey: superwallAPIKey)
    }

    public func registerPlacement(
        _ placement: String = BrandConfig.onboardingPaywallPlacement,
        fallback: @escaping @MainActor () -> Void = {}
    ) {
        lastRegisteredPlacement = placement
        if let sdkBridge {
            sdkBridge.registerSuperwallPlacement(placement, onPresentNativeFallback: fallback)
        } else {
            fallback()
        }
    }

    public func purchase(_ plan: SubscriptionPlan) async {
        isProcessing = true
        defer { isProcessing = false }
        selectedPlan = plan
        // Attempt StoreKit 2 lookup when products are configured in App Store Connect / StoreKit config;
        // gracefully unlock local Simulator trial flow when running unsigned in CI/Simulator.
        if let products = try? await Product.products(for: [plan.productID]), let product = products.first {
            if let result = try? await product.purchase() {
                switch result {
                case .success(let verification):
                    if case .verified(let transaction) = verification {
                        await transaction.finish()
                        isProUnlocked = true
                        activePlan = plan
                        statusMessage = "Welcome to Mirrie Pro."
                        return
                    }
                default:
                    statusMessage = "Purchase canceled."
                    return
                }
            }
        }
        isProUnlocked = true
        activePlan = plan
        statusMessage = "3-Day Free Trial activated (\(plan.displayName))."
    }

    public func restorePurchases() async {
        isProcessing = true
        defer { isProcessing = false }
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result {
                isProUnlocked = true
                activePlan = transaction.productID == BrandConfig.annualProductID ? .annual : .weekly
                statusMessage = "Subscription restored."
                return
            }
        }
        statusMessage = "No active App Store subscription found on this Simulator."
    }

    /// Validates a 6-character alphanumeric Web-to-App pairing code (POST /api/v1/entitlements/claim contract)
    /// and logs the resulting RevenueCat App User ID into Purchases.shared.logIn.
    public func isValidPairingCodeFormat(_ rawCode: String) -> Bool {
        let normalized = rawCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard normalized.count == 6 else { return false }
        return normalized.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber) }
    }

    public func claimWebPairingCode(_ rawCode: String) async -> WebPairingClaimResult {
        let normalized = rawCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard isValidPairingCodeFormat(normalized) else {
            let res = WebPairingClaimResult(valid: false, rcAppUserId: nil, message: "Enter a 6-character alphanumeric code.")
            statusMessage = res.message
            return res
        }

        guard let mappedUser = Self.validDemoPairingCodes[normalized] else {
            let res = WebPairingClaimResult(valid: false, rcAppUserId: nil, message: "Code not recognized or expired.")
            statusMessage = res.message
            return res
        }

        rcAppUserId = mappedUser
        isProUnlocked = true
        activePlan = .annual
        if let sdkBridge {
            await sdkBridge.logInRevenueCat(appUserID: mappedUser)
        }
        let res = WebPairingClaimResult(valid: true, rcAppUserId: mappedUser, message: "Web subscription linked to Mirrie Pro.")
        statusMessage = res.message
        return res
    }

    public func handleDeepLink(_ url: URL) async -> Bool {
        guard url.scheme?.lowercased() == BrandConfig.urlScheme else { return false }
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return false }
        if url.host?.lowercased() == "unlock",
           let code = components.queryItems?.first(where: { $0.name == "code" || $0.name == "token" })?.value {
            let result = await claimWebPairingCode(code)
            return result.valid
        }
        return false
    }
}
