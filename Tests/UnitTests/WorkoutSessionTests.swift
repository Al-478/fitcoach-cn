import XCTest
@testable import FitCoach

final class WorkoutSessionTests: XCTestCase {
    func testVolumeCalculation() {
        let session = WorkoutSessionEntity(
            title: "测试训练",
            exerciseLogs: [
                ExerciseLogEntity(
                    exerciseID: UUID(),
                    exerciseName: "哑铃推举",
                    order: 1,
                    sets: [
                        SetLogEntity(setIndex: 1, weightKg: 6, reps: 10, isCompleted: true),
                        SetLogEntity(setIndex: 2, weightKg: 6, reps: 8, isCompleted: true),
                        SetLogEntity(setIndex: 3, weightKg: 6, reps: 8, isCompleted: false)
                    ]
                )
            ]
        )

        XCTAssertEqual(WorkoutVolumeCalculator.totalVolume(for: session), 108)
    }
}
