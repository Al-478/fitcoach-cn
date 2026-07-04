import Foundation

final class MockHealthKitService: HealthKitServiceProtocol {
    var authorizationStatus: HealthAuthorizationStatus = .authorized
    var summary = HealthSummary(stepCount: 6482, activeEnergyKcal: 318, heartRate: 72, bodyMassKg: 67.8, isAuthorized: true)

    func requestAuthorization() async throws -> HealthAuthorizationStatus {
        authorizationStatus
    }

    func fetchTodaySummary() async throws -> HealthSummary {
        authorizationStatus == .authorized ? summary : .empty
    }

    func fetchBodyMassHistory(days: Int) async throws -> [BodyMassSample] {
        (0..<days).map { offset in
            BodyMassSample(date: Calendar.current.date(byAdding: .day, value: -offset, to: Date()) ?? Date(), kg: 67.8 - Double(offset % 3) * 0.1)
        }
    }

    func saveWorkout(_ session: WorkoutSessionEntity) async throws {
        // Mock 不写入系统健康，仅用于 Windows 阶段业务闭环。
    }
}

final class MockAIClient: AIClientProtocol {
    var shouldFail = false

    func generatePlanExplanation(input: PlanExplanationInput) async throws -> String {
        if shouldFail { throw AIError.remoteFailed }
        return "AI 已根据你的目标、器械和每周频率安排训练。今天先稳住动作质量，不追求极限重量。"
    }

    func generateWorkoutReview(input: WorkoutReviewInput) async throws -> WorkoutReview {
        if shouldFail { throw AIError.remoteFailed }
        return WorkoutReview(
            summary: "这次训练完成度不错，RPE \(input.rpe) 说明强度适中。",
            nextSuggestion: "下次同类动作可以小幅增加 1 到 2 次重复，仍然保留余力。"
        )
    }

    func suggestExerciseReplacement(input: ReplacementInput) async throws -> [ExerciseSuggestion] {
        if shouldFail { throw AIError.remoteFailed }
        return [
            ExerciseSuggestion(name: "弹力带划船", reason: "目标肌群相近，对肩部压力更低。"),
            ExerciseSuggestion(name: "坐姿哑铃推举", reason: "比站姿更稳定，适合今天保守训练。")
        ]
    }
}

final class MockSubscriptionService: SubscriptionServiceProtocol {
    var entitlement: ProEntitlement = .free

    func currentEntitlement() async -> ProEntitlement {
        entitlement
    }

    func loadProducts() async throws -> [SubscriptionProductInfo] {
        [
            SubscriptionProductInfo(id: "fitcoach.pro.monthly", title: "FitCoach Pro 月订阅", priceText: "¥18/月", periodText: "按月自动续订"),
            SubscriptionProductInfo(id: "fitcoach.pro.yearly", title: "FitCoach Pro 年订阅", priceText: "¥128/年", periodText: "按年自动续订")
        ]
    }

    func purchase(productID: String) async throws -> PurchaseResult {
        entitlement = .pro(expiresAt: nil)
        return .success
    }

    func restorePurchases() async throws {
        entitlement = .pro(expiresAt: nil)
    }
}

final class MockNotificationService: NotificationServiceProtocol {
    var isAuthorized = true

    func requestAuthorization() async throws -> Bool {
        isAuthorized
    }

    func scheduleTrainingReminder(weekday: Int, hour: Int, minute: Int) async throws {
        // Mock 只记录调用意图，不触发系统通知。
    }

    func cancelTrainingReminders() async {
    }
}

final class MockAnalyticsService: AnalyticsServiceProtocol {
    private(set) var events: [AnalyticsEvent] = []

    func track(_ event: AnalyticsEvent, parameters: [String: String] = [:]) {
        events.append(event)
    }
}
