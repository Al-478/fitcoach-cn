import XCTest
@testable import FitCoach

@MainActor
final class PlanGenerationServiceTests: XCTestCase {
    func testGenerateSevenDayPlan() async throws {
        let profile = UserProfileEntity(
            goal: .bodyShape,
            experience: .beginner,
            weeklyFrequency: 3,
            sessionMinutes: 30,
            trainingLocation: .home,
            equipment: [.bodyweight, .yogaMat],
            limitations: []
        )
        let service = PlanGenerationService(
            exerciseRepository: InMemoryExerciseRepository(),
            aiService: AIService(client: MockAIClient(), safetyFilter: SafetyFilter()),
            safetyPolicy: SafetyPolicy()
        )

        let plan = try await service.generatePlan(for: profile)

        XCTAssertEqual(plan.days.count, 7)
        XCTAssertTrue(plan.days.filter { $0.status != .rest }.allSatisfy { $0.exercises.count <= 5 })
    }

    func testBodyweightPlanDoesNotUseBarbell() async throws {
        let profile = UserProfileEntity(
            goal: .bodyShape,
            experience: .beginner,
            weeklyFrequency: 3,
            sessionMinutes: 30,
            trainingLocation: .home,
            equipment: [.bodyweight],
            limitations: []
        )
        let service = PlanGenerationService(
            exerciseRepository: InMemoryExerciseRepository(),
            aiService: AIService(client: MockAIClient(), safetyFilter: SafetyFilter()),
            safetyPolicy: SafetyPolicy()
        )

        let plan = try await service.generatePlan(for: profile)
        let equipment = plan.days.flatMap(\.exercises).flatMap(\.equipment)

        XCTAssertFalse(equipment.contains(.barbell))
        XCTAssertFalse(equipment.contains(.machine))
    }
}
