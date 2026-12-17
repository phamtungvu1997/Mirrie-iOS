import Foundation
import Observation
import StoreKit

/// StoreKit 2 manager. Loads products from Mirrie.storekit (wired into the Mirrie scheme) and
/// falls back to static pricing so the paywall always renders (CI, previews, offline).
@MainActor
@Observable
final class StoreKitManager {
    enum ProductID {
        static let annual = "com.mirrie.pro.annual"
        static let monthly = "com.mirrie.pro.monthly"
        static let welcomeAnnual = "com.mirrie.pro.annual.welcome"
        static let all = [annual, monthly, welcomeAnnual]
    }

    private(set) var products: [String: Product] = [:]
    private(set) var isPro = false
    private(set) var isLoading = false
    private(set) var isPurchasing = false
    var lastError: String?

    private var updatesTask: Task<Void, Never>?

    private let fallbackPrices: [String: String] = [
        ProductID.annual: "$59.99",
        ProductID.monthly: "$12.99",
        ProductID.welcomeAnnual: "$35.99"
    ]

    init(autoLoad: Bool = true) {
        guard autoLoad, !LaunchConfiguration.isRunningTests else { return }
        updatesTask = Task { [weak self] in
            for await update in Transaction.updates {
                if case .verified(let transaction) = update {
                    await transaction.finish()
                    await self?.refreshEntitlements()
                }
            }
        }
        Task { [weak self] in
            await self?.loadProducts()
            await self?.refreshEntitlements()
        }
    }

    func loadProducts() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let loaded = try await Product.products(for: ProductID.all)
            var map: [String: Product] = [:]
            for product in loaded { map[product.id] = product }
            products = map
        } catch {
            lastError = error.localizedDescription
        }
    }

    func displayPrice(_ id: String) -> String {
        products[id]?.displayPrice ?? fallbackPrices[id] ?? "—"
    }

    /// "$4.99/mo" style equivalent for the annual plan.
    func monthlyEquivalent(_ id: String) -> String {
        if let product = products[id] {
            let monthly = product.price / 12
            return monthly.formatted(product.priceFormatStyle) + "/mo"
        }
        return id == ProductID.welcomeAnnual ? "$2.99/mo" : "$4.99/mo"
    }

    func hasFreeTrial(_ id: String) -> Bool {
        if let offer = products[id]?.subscription?.introductoryOffer {
            return offer.paymentMode == .freeTrial
        }
        return id == ProductID.annual
    }

    @discardableResult
    func purchase(_ id: String) async -> Bool {
        guard let product = products[id] else {
            lastError = "Store unavailable right now. Please try again."
            return false
        }
        isPurchasing = true
        defer { isPurchasing = false }
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified(let transaction) = verification {
                    await transaction.finish()
                    isPro = true
                    return true
                }
                return false
            case .userCancelled, .pending:
                return false
            @unknown default:
                return false
            }
        } catch {
            lastError = error.localizedDescription
            return false
        }
    }

    func restore() async {
        do {
            try await AppStore.sync()
        } catch {
            lastError = error.localizedDescription
        }
        await refreshEntitlements()
    }

    func refreshEntitlements() async {
        var active = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               ProductID.all.contains(transaction.productID),
               transaction.revocationDate == nil {
                active = true
            }
        }
        isPro = active
    }
}
