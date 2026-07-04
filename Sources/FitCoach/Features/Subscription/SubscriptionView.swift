import SwiftUI

@MainActor
@Observable
final class SubscriptionViewModel {
    var products: [SubscriptionProductInfo] = []
    var entitlement: ProEntitlement = .free
    var isLoading = false
    var message: String?

    private let service: SubscriptionServiceProtocol

    init(service: SubscriptionServiceProtocol) {
        self.service = service
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        entitlement = await service.currentEntitlement()
        products = (try? await service.loadProducts()) ?? []
    }

    func purchase(_ product: SubscriptionProductInfo) async {
        do {
            let result = try await service.purchase(productID: product.id)
            switch result {
            case .success: message = "订阅已生效。"
            case .cancelled: message = "已取消购买。"
            case .pending: message = "购买处理中，请稍后查看。"
            }
            entitlement = await service.currentEntitlement()
        } catch {
            message = "购买失败，请稍后再试。"
        }
    }

    func restore() async {
        do {
            try await service.restorePurchases()
            entitlement = await service.currentEntitlement()
            message = "恢复购买已完成。"
        } catch {
            message = "恢复购买失败。"
        }
    }
}

struct SubscriptionView: View {
    @State var viewModel: SubscriptionViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: FCSpacing.md) {
                Text("FitCoach Pro")
                    .font(.largeTitle.bold())
                Text("解锁 AI 周计划、自动调整训练量、深度复盘和 HealthKit 趋势分析。核心训练功能不会被强行阻断。")
                    .foregroundStyle(FCColor.textSecondary)
                ForEach(viewModel.products) { product in
                    VStack(alignment: .leading, spacing: FCSpacing.sm) {
                        Text(product.title)
                            .font(.headline)
                        Text("\(product.priceText) · \(product.periodText)")
                            .foregroundStyle(FCColor.textSecondary)
                        PrimaryButton(title: "选择 \(product.title)") {
                            Task { await viewModel.purchase(product) }
                        }
                    }
                    .fcCard()
                }
                SecondaryButton(title: "恢复购买", systemImage: "arrow.clockwise") {
                    Task { await viewModel.restore() }
                }
                Text("订阅会通过 Apple ID 自动续订，可在 App Store 账户设置中取消。购买前请阅读隐私政策和用户协议。")
                    .font(.footnote)
                    .foregroundStyle(FCColor.textSecondary)
                if let message = viewModel.message {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(FCColor.primary)
                }
            }
            .padding(FCSpacing.md)
        }
        .task { await viewModel.load() }
        .navigationTitle("订阅")
        .background(FCColor.pageBackground.ignoresSafeArea())
    }
}
