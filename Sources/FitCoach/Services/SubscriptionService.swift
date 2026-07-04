import Foundation
import StoreKit

enum SubscriptionProductID {
    static let monthly = "fitcoach.pro.monthly"
    static let yearly = "fitcoach.pro.yearly"
    static let all = [monthly, yearly]
}

@MainActor
final class StoreKitSubscriptionService: SubscriptionServiceProtocol {
    private var cachedProducts: [Product] = []

    func currentEntitlement() async -> ProEntitlement {
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result,
                  SubscriptionProductID.all.contains(transaction.productID) else {
                continue
            }
            return .pro(expiresAt: transaction.expirationDate)
        }
        return .free
    }

    func loadProducts() async throws -> [SubscriptionProductInfo] {
        cachedProducts = try await Product.products(for: SubscriptionProductID.all)
        return cachedProducts.map { product in
            SubscriptionProductInfo(
                id: product.id,
                title: product.displayName,
                priceText: product.displayPrice,
                periodText: product.subscription?.subscriptionPeriod.localizedText ?? "自动续订"
            )
        }
    }

    func purchase(productID: String) async throws -> PurchaseResult {
        if cachedProducts.isEmpty {
            _ = try await loadProducts()
        }
        guard let product = cachedProducts.first(where: { $0.id == productID }) else {
            throw StoreKitError.productUnavailable
        }
        let result = try await product.purchase()
        switch result {
        case .success(let verification):
            if case .verified(let transaction) = verification {
                await transaction.finish()
                return .success
            }
            throw StoreKitError.verificationFailed
        case .userCancelled:
            return .cancelled
        case .pending:
            return .pending
        @unknown default:
            return .pending
        }
    }

    func restorePurchases() async throws {
        try await AppStore.sync()
    }
}

enum StoreKitError: LocalizedError {
    case productUnavailable
    case verificationFailed

    var errorDescription: String? {
        switch self {
        case .productUnavailable: "暂时无法加载订阅商品，请稍后再试。"
        case .verificationFailed: "购买验证失败，请检查 Apple ID 状态。"
        }
    }
}

private extension Product.SubscriptionPeriod {
    var localizedText: String {
        switch unit {
        case .day: "每 \(value) 天自动续订"
        case .week: "每 \(value) 周自动续订"
        case .month: value == 1 ? "按月自动续订" : "每 \(value) 个月自动续订"
        case .year: value == 1 ? "按年自动续订" : "每 \(value) 年自动续订"
        @unknown default: "自动续订"
        }
    }
}
