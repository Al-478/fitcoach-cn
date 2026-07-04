import SwiftData
import XCTest
@testable import FitCoach

@MainActor
final class RepositoryTests: XCTestCase {
    func testUserProfileSaveAndRead() async throws {
        let container = try makeContainer()
        let repository = SwiftDataUserProfileRepository(context: container.mainContext)
        var draft = UserProfileDraft()
        draft.goal = .bodyShape
        draft.experience = .beginner
        draft.location = .home
        draft.equipment = [.bodyweight]

        let saved = try await repository.saveProfile(from: draft)
        let loaded = try await repository.currentProfile()

        XCTAssertEqual(saved.id, loaded?.id)
        XCTAssertEqual(loaded?.goal, .bodyShape)
    }

    func testExerciseSeedDataCount() async throws {
        let container = try makeContainer()
        let repository = SwiftDataExerciseRepository(context: container.mainContext)

        try await repository.seedIfNeeded()
        let all = try await repository.allExercises()

        XCTAssertGreaterThanOrEqual(all.count, 80)
    }

    func testExerciseFiltering() async throws {
        let repository = InMemoryExerciseRepository()

        let result = try await repository.search(query: "推举", muscle: .shoulders, equipment: .dumbbell, difficulty: nil)

        XCTAssertTrue(result.contains { $0.name.contains("推举") })
    }

    private func makeContainer() throws -> ModelContainer {
        let schema = Schema([
            UserProfileEntity.self,
            ExerciseEntity.self,
            WorkoutPlanEntity.self,
            WorkoutDayEntity.self,
            PlannedExerciseEntity.self,
            WorkoutSessionEntity.self,
            ExerciseLogEntity.self,
            SetLogEntity.self
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return try ModelContainer(for: schema, configurations: [configuration])
    }
}
