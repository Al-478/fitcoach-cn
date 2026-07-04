import XCTest
@testable import FitCoach

final class InsightsAggregatorTests: XCTestCase {
    func testEmptySessionsReturnEmptySummary() {
        let summary = InsightsAggregator().aggregate(sessions: [])

        XCTAssertEqual(summary.weekWorkoutCount, 0)
        XCTAssertEqual(summary.weekDurationMinutes, 0)
        XCTAssertTrue(summary.explanation.contains("数据还不够"))
    }

    func testWeeklySummary() {
        let session = WorkoutSessionEntity(title: "训练", startedAt: Date(), durationSeconds: 1800, totalVolume: 1200)

        let summary = InsightsAggregator().aggregate(sessions: [session])

        XCTAssertEqual(summary.weekWorkoutCount, 1)
        XCTAssertEqual(summary.weekDurationMinutes, 30)
        XCTAssertEqual(summary.weekVolume, 1200)
    }
}
