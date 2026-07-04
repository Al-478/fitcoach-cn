import Foundation

protocol HealthKitServiceProtocol {
    func requestAuthorization() async throws -> HealthAuthorizationStatus
    func fetchTodaySummary() async throws -> HealthSummary
    func fetchBodyMassHistory(days: Int) async throws -> [BodyMassSample]
    func saveWorkout(_ session: WorkoutSessionEntity) async throws
}

protocol AIClientProtocol {
    func generatePlanExplanation(input: PlanExplanationInput) async throws -> String
    func generateWorkoutReview(input: WorkoutReviewInput) async throws -> WorkoutReview
    func suggestExerciseReplacement(input: ReplacementInput) async throws -> [ExerciseSuggestion]
}

protocol AIServiceProtocol {
    func explainPlan(profile: UserProfileEntity) async -> String
    func reviewWorkout(session: WorkoutSessionEntity, rpe: Int) async -> WorkoutReview
    func suggestReplacement(for exercise: ExerciseEntity, availableEquipment: [Equipment], feedback: String) async -> [ExerciseSuggestion]
}

protocol PlanGenerationServiceProtocol {
    func generatePlan(for profile: UserProfileEntity) async throws -> WorkoutPlanEntity
}

protocol SubscriptionServiceProtocol {
    func currentEntitlement() async -> ProEntitlement
    func loadProducts() async throws -> [SubscriptionProductInfo]
    func purchase(productID: String) async throws -> PurchaseResult
    func restorePurchases() async throws
}

protocol NotificationServiceProtocol {
    func requestAuthorization() async throws -> Bool
    func scheduleTrainingReminder(weekday: Int, hour: Int, minute: Int) async throws
    func cancelTrainingReminders() async
}

protocol AnalyticsServiceProtocol {
    func track(_ event: AnalyticsEvent, parameters: [String: String])
}

extension AnalyticsServiceProtocol {
    func track(_ event: AnalyticsEvent) {
        track(event, parameters: [:])
    }
}

protocol ShareServiceProtocol {
    func makeWorkoutShareText(session: WorkoutSessionEntity) -> String
}

protocol LocalDataResetServiceProtocol {
    func deleteAllLocalData() async throws
}
