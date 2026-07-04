import XCTest
@testable import FitCoach

final class AIServiceTests: XCTestCase {
    func testSafetyFilterBlocksUnsafeContent() {
        XCTAssertThrowsError(try SafetyFilter().validate("疼痛也坚持训练可以治疗腰痛"))
    }

    func testAIServiceFallbackWhenClientFails() async {
        let client = MockAIClient()
        client.shouldFail = true
        let service = AIService(client: client, safetyFilter: SafetyFilter())
        let profile = UserProfileEntity(
            goal: .bodyShape,
            experience: .beginner,
            weeklyFrequency: 3,
            sessionMinutes: 30,
            trainingLocation: .home,
            equipment: [.bodyweight],
            limitations: []
        )

        let explanation = await service.explainPlan(profile: profile)

        XCTAssertTrue(explanation.contains("基础计划"))
    }

    func testHealthSummarySanitizationDoesNotExposeRawHeartRate() {
        let sanitized = SafetyFilter().sanitizedHealthSummary(HealthSummary(stepCount: 7000, activeEnergyKcal: 300, heartRate: 72, bodyMassKg: 68, isAuthorized: true))

        XCTAssertNil(sanitized["heartRate"])
        XCTAssertEqual(sanitized["activityLevel"], "今日活动量正常")
    }
}
