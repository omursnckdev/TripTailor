import Foundation
import RevenueCat

class RevenueCatService {
    static let shared = RevenueCatService()

    private let apiKey = ProcessInfo.processInfo.environment["REVENUECAT_API_KEY"] ?? ""

    private init() {}

    func configure() {
        Purchases.logLevel = .debug
        Purchases.configure(withAPIKey: apiKey)
    }

    func configureWith(userId: String) {
        Purchases.configure(withAPIKey: apiKey, appUserID: userId)
    }

    // MARK: - Subscription Management

    func getOfferings() async throws -> Offerings {
        return try await Purchases.shared.offerings()
    }

    func purchase(package: Package) async throws -> PurchaseResultData {
        let (transaction, customerInfo, userCancelled) = try await Purchases.shared.purchase(package: package)

        return PurchaseResultData(
            transaction: transaction,
            customerInfo: customerInfo,
            userCancelled: userCancelled
        )
    }

    func restorePurchases() async throws -> CustomerInfo {
        return try await Purchases.shared.restorePurchases()
    }

    func checkSubscriptionStatus() async throws -> Bool {
        let customerInfo = try await Purchases.shared.customerInfo()
        return customerInfo.entitlements["premium"]?.isActive == true
    }

    func getCustomerInfo() async throws -> CustomerInfo {
        return try await Purchases.shared.customerInfo()
    }

    // MARK: - Subscription Plans

    struct SubscriptionPlan {
        let title: String
        let description: String
        let features: [String]
        let package: Package
    }

    func getSubscriptionPlans() async throws -> [SubscriptionPlan] {
        let offerings = try await getOfferings()

        guard let currentOffering = offerings.current else {
            return []
        }

        var plans: [SubscriptionPlan] = []

        // Monthly Plan
        if let monthlyPackage = currentOffering.monthly {
            plans.append(SubscriptionPlan(
                title: "Monthly",
                description: monthlyPackage.storeProduct.localizedPriceString + "/month",
                features: premiumFeatures,
                package: monthlyPackage
            ))
        }

        // Annual Plan
        if let annualPackage = currentOffering.annual {
            plans.append(SubscriptionPlan(
                title: "Annual",
                description: annualPackage.storeProduct.localizedPriceString + "/year",
                features: premiumFeatures + ["Save 30%"],
                package: annualPackage
            ))
        }

        // Lifetime Plan
        if let lifetimePackage = currentOffering.lifetime {
            plans.append(SubscriptionPlan(
                title: "Lifetime",
                description: "One-time payment of " + lifetimePackage.storeProduct.localizedPriceString,
                features: premiumFeatures + ["Pay once, use forever"],
                package: lifetimePackage
            ))
        }

        return plans
    }

    private let premiumFeatures = [
        "Unlimited trips",
        "AI-powered route optimization",
        "Advanced budget tracking",
        "Offline access to all trips",
        "Priority support",
        "Early access to new features",
        "Ad-free experience"
    ]
}

struct PurchaseResultData {
    let transaction: StoreTransaction?
    let customerInfo: CustomerInfo
    let userCancelled: Bool
}
