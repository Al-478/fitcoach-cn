import Foundation
import SwiftData

protocol UserProfileRepositoryProtocol {
    func currentProfile() async throws -> UserProfileEntity?
    func saveProfile(from draft: UserProfileDraft) async throws -> UserProfileEntity
    func deleteProfile() async throws
}

protocol ExerciseRepositoryProtocol {
    func seedIfNeeded() async throws
    func allExercises() async throws -> [ExerciseEntity]
    func search(query: String, muscle: MuscleGroup?, equipment: Equipment?, difficulty: ExerciseDifficulty?) async throws -> [ExerciseEntity]
    func alternatives(for exercise: ExerciseEntity, availableEquipment: [Equipment]) async throws -> [ExerciseEntity]
}

protocol WorkoutPlanRepositoryProtocol {
    func currentPlan() async throws -> WorkoutPlanEntity?
    func save(_ plan: WorkoutPlanEntity) async throws
    func todayWorkout(on date: Date) async throws -> WorkoutDayEntity?
    func deleteAllPlans() async throws
}

protocol WorkoutSessionRepositoryProtocol {
    func save(_ session: WorkoutSessionEntity) async throws
    func allSessions() async throws -> [WorkoutSessionEntity]
    func recentSessions(limit: Int) async throws -> [WorkoutSessionEntity]
    func deleteAllSessions() async throws
}

@MainActor
final class SwiftDataUserProfileRepository: UserProfileRepositoryProtocol {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func currentProfile() async throws -> UserProfileEntity? {
        try context.fetch(FetchDescriptor<UserProfileEntity>()).first
    }

    func saveProfile(from draft: UserProfileDraft) async throws -> UserProfileEntity {
        guard let goal = draft.goal, let experience = draft.experience, let location = draft.location else {
            throw RepositoryError.validationFailed("必填评估项未完成")
        }

        if let existing = try await currentProfile() {
            existing.goalRawValue = goal.rawValue
            existing.genderRawValue = draft.gender.rawValue
            existing.birthYear = draft.birthYear
            existing.heightCm = draft.heightCm
            existing.weightKg = draft.weightKg
            existing.experienceRawValue = experience.rawValue
            existing.weeklyFrequency = draft.weeklyFrequency
            existing.sessionMinutes = draft.sessionMinutes
            existing.trainingLocationRawValue = location.rawValue
            existing.equipmentRawValues = draft.equipment.map(\.rawValue)
            existing.limitations = draft.limitations
            existing.updatedAt = Date()
            try context.save()
            return existing
        }

        let profile = UserProfileEntity(
            goal: goal,
            gender: draft.gender,
            birthYear: draft.birthYear,
            heightCm: draft.heightCm,
            weightKg: draft.weightKg,
            experience: experience,
            weeklyFrequency: draft.weeklyFrequency,
            sessionMinutes: draft.sessionMinutes,
            trainingLocation: location,
            equipment: Array(draft.equipment),
            limitations: draft.limitations
        )
        context.insert(profile)
        try context.save()
        return profile
    }

    func deleteProfile() async throws {
        for profile in try context.fetch(FetchDescriptor<UserProfileEntity>()) {
            context.delete(profile)
        }
        try context.save()
    }
}

@MainActor
final class SwiftDataExerciseRepository: ExerciseRepositoryProtocol {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func seedIfNeeded() async throws {
        let current = try context.fetch(FetchDescriptor<ExerciseEntity>())
        guard current.count < ExerciseSeedData.definitions.count else { return }
        current.forEach(context.delete)
        ExerciseSeedData.makeEntities().forEach(context.insert)
        try context.save()
    }

    func allExercises() async throws -> [ExerciseEntity] {
        try context.fetch(FetchDescriptor<ExerciseEntity>())
            .sorted { $0.name < $1.name }
    }

    func search(query: String, muscle: MuscleGroup?, equipment: Equipment?, difficulty: ExerciseDifficulty?) async throws -> [ExerciseEntity] {
        try await allExercises().filter { exercise in
            let queryMatch = query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                || exercise.name.localizedCaseInsensitiveContains(query)
                || (exercise.englishName?.localizedCaseInsensitiveContains(query) ?? false)
            let muscleMatch = muscle == nil || exercise.muscleGroups.contains(muscle!)
            let equipmentMatch = equipment == nil || exercise.equipment.contains(equipment!)
            let difficultyMatch = difficulty == nil || exercise.difficulty == difficulty
            return queryMatch && muscleMatch && equipmentMatch && difficultyMatch
        }
    }

    func alternatives(for exercise: ExerciseEntity, availableEquipment: [Equipment]) async throws -> [ExerciseEntity] {
        let muscles = Set(exercise.muscleGroups)
        let equipment = Set(availableEquipment)
        return try await allExercises()
            .filter { candidate in
                candidate.id != exercise.id
                && !Set(candidate.muscleGroups).isDisjoint(with: muscles)
                && !Set(candidate.equipment).isDisjoint(with: equipment)
                && candidate.difficulty != .hard
            }
            .prefix(8)
            .map { $0 }
    }
}

@MainActor
final class SwiftDataWorkoutPlanRepository: WorkoutPlanRepositoryProtocol {
    private let context: ModelContext
    private let calendar: Calendar

    init(context: ModelContext, calendar: Calendar = .current) {
        self.context = context
        self.calendar = calendar
    }

    func currentPlan() async throws -> WorkoutPlanEntity? {
        try context.fetch(FetchDescriptor<WorkoutPlanEntity>())
            .sorted { $0.createdAt > $1.createdAt }
            .first
    }

    func save(_ plan: WorkoutPlanEntity) async throws {
        try await deleteAllPlans()
        context.insert(plan)
        try context.save()
    }

    func todayWorkout(on date: Date = Date()) async throws -> WorkoutDayEntity? {
        guard let plan = try await currentPlan() else { return nil }
        return plan.days.first { calendar.isDate($0.date, inSameDayAs: date) }
    }

    func deleteAllPlans() async throws {
        for plan in try context.fetch(FetchDescriptor<WorkoutPlanEntity>()) {
            context.delete(plan)
        }
        try context.save()
    }
}

@MainActor
final class SwiftDataWorkoutSessionRepository: WorkoutSessionRepositoryProtocol {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func save(_ session: WorkoutSessionEntity) async throws {
        session.totalVolume = WorkoutVolumeCalculator.totalVolume(for: session)
        if session.endedAt == nil {
            session.endedAt = Date()
        }
        context.insert(session)
        try context.save()
    }

    func allSessions() async throws -> [WorkoutSessionEntity] {
        try context.fetch(FetchDescriptor<WorkoutSessionEntity>())
            .sorted { $0.startedAt > $1.startedAt }
    }

    func recentSessions(limit: Int) async throws -> [WorkoutSessionEntity] {
        Array(try await allSessions().prefix(limit))
    }

    func deleteAllSessions() async throws {
        for session in try context.fetch(FetchDescriptor<WorkoutSessionEntity>()) {
            context.delete(session)
        }
        try context.save()
    }
}

enum RepositoryError: LocalizedError {
    case validationFailed(String)

    var errorDescription: String? {
        switch self {
        case .validationFailed(let message): message
        }
    }
}

enum WorkoutVolumeCalculator {
    static func totalVolume(for session: WorkoutSessionEntity) -> Double {
        session.exerciseLogs.flatMap(\.sets).reduce(0) { $0 + $1.volume }
    }
}

@MainActor
final class SwiftDataResetService: LocalDataResetServiceProtocol {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func deleteAllLocalData() async throws {
        for item in try context.fetch(FetchDescriptor<UserProfileEntity>()) { context.delete(item) }
        for item in try context.fetch(FetchDescriptor<WorkoutPlanEntity>()) { context.delete(item) }
        for item in try context.fetch(FetchDescriptor<WorkoutSessionEntity>()) { context.delete(item) }
        try context.save()
    }
}

@MainActor
final class InMemoryWorkoutSessionRepository: WorkoutSessionRepositoryProtocol {
    private(set) var sessions: [WorkoutSessionEntity] = []

    func save(_ session: WorkoutSessionEntity) async throws {
        session.totalVolume = WorkoutVolumeCalculator.totalVolume(for: session)
        sessions.append(session)
    }

    func allSessions() async throws -> [WorkoutSessionEntity] {
        sessions.sorted { $0.startedAt > $1.startedAt }
    }

    func recentSessions(limit: Int) async throws -> [WorkoutSessionEntity] {
        Array(try await allSessions().prefix(limit))
    }

    func deleteAllSessions() async throws {
        sessions.removeAll()
    }
}
