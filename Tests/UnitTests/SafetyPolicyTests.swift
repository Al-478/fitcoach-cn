import XCTest
@testable import FitCoach

final class SafetyPolicyTests: XCTestCase {
    func testKneeLimitationAvoidsHighImpactExercise() {
        let exercise = ExerciseEntity(
            name: "深蹲跳",
            muscleGroups: [.legs],
            equipment: [.bodyweight],
            difficulty: .hard,
            instructions: [],
            commonMistakes: [],
            isHighImpact: true
        )
        let constraints = PlanConstraints(
            goal: .bodyShape,
            experience: .novice,
            weeklyFrequency: 3,
            sessionMinutes: 30,
            location: .home,
            equipment: [.bodyweight],
            limitations: ["膝盖不适"]
        )

        XCTAssertFalse(SafetyPolicy().isExerciseAllowed(exercise, constraints: constraints))
    }

    func testHighRPEReducesNextVolume() {
        XCTAssertEqual(SafetyPolicy().nextVolumeMultiplier(recentRPE: [8, 9]), 0.85)
        XCTAssertEqual(SafetyPolicy().nextVolumeMultiplier(recentRPE: [6, 8]), 1.0)
    }
}
