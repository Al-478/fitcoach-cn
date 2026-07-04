import Foundation
import SwiftData

@Model
final class UserProfileEntity: Identifiable {
    @Attribute(.unique) var id: UUID
    var goalRawValue: String
    var genderRawValue: String
    var birthYear: Int?
    var heightCm: Double?
    var weightKg: Double?
    var experienceRawValue: String
    var weeklyFrequency: Int
    var sessionMinutes: Int
    var trainingLocationRawValue: String
    var equipmentRawValues: [String]
    var limitations: [String]
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        goal: FitnessGoal,
        gender: Gender = .undisclosed,
        birthYear: Int? = nil,
        heightCm: Double? = nil,
        weightKg: Double? = nil,
        experience: ExperienceLevel,
        weeklyFrequency: Int,
        sessionMinutes: Int,
        trainingLocation: TrainingLocation,
        equipment: [Equipment],
        limitations: [String],
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.goalRawValue = goal.rawValue
        self.genderRawValue = gender.rawValue
        self.birthYear = birthYear
        self.heightCm = heightCm
        self.weightKg = weightKg
        self.experienceRawValue = experience.rawValue
        self.weeklyFrequency = weeklyFrequency
        self.sessionMinutes = sessionMinutes
        self.trainingLocationRawValue = trainingLocation.rawValue
        self.equipmentRawValues = equipment.map(\.rawValue)
        self.limitations = limitations
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    var goal: FitnessGoal { FitnessGoal(rawValue: goalRawValue) ?? .bodyShape }
    var gender: Gender { Gender(rawValue: genderRawValue) ?? .undisclosed }
    var experience: ExperienceLevel { ExperienceLevel(rawValue: experienceRawValue) ?? .beginner }
    var trainingLocation: TrainingLocation { TrainingLocation(rawValue: trainingLocationRawValue) ?? .home }
    var equipment: [Equipment] { equipmentRawValues.compactMap(Equipment.init(rawValue:)) }
}

@Model
final class ExerciseEntity: Identifiable {
    @Attribute(.unique) var id: UUID
    var name: String
    var englishName: String?
    var muscleGroupRawValues: [String]
    var equipmentRawValues: [String]
    var difficultyRawValue: String
    var instructions: [String]
    var commonMistakes: [String]
    var contraindications: [String]
    var alternativeIDs: [UUID]
    var isHighImpact: Bool

    init(
        id: UUID = UUID(),
        name: String,
        englishName: String? = nil,
        muscleGroups: [MuscleGroup],
        equipment: [Equipment],
        difficulty: ExerciseDifficulty,
        instructions: [String],
        commonMistakes: [String],
        contraindications: [String] = [],
        alternativeIDs: [UUID] = [],
        isHighImpact: Bool = false
    ) {
        self.id = id
        self.name = name
        self.englishName = englishName
        self.muscleGroupRawValues = muscleGroups.map(\.rawValue)
        self.equipmentRawValues = equipment.map(\.rawValue)
        self.difficultyRawValue = difficulty.rawValue
        self.instructions = instructions
        self.commonMistakes = commonMistakes
        self.contraindications = contraindications
        self.alternativeIDs = alternativeIDs
        self.isHighImpact = isHighImpact
    }

    var muscleGroups: [MuscleGroup] { muscleGroupRawValues.compactMap(MuscleGroup.init(rawValue:)) }
    var equipment: [Equipment] { equipmentRawValues.compactMap(Equipment.init(rawValue:)) }
    var difficulty: ExerciseDifficulty { ExerciseDifficulty(rawValue: difficultyRawValue) ?? .normal }
}

@Model
final class WorkoutPlanEntity: Identifiable {
    @Attribute(.unique) var id: UUID
    var startDate: Date
    var endDate: Date
    var goalRawValue: String
    var sourceRawValue: String
    @Relationship(deleteRule: .cascade) var days: [WorkoutDayEntity]
    var aiExplanation: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        startDate: Date,
        endDate: Date,
        goal: FitnessGoal,
        source: PlanSource,
        days: [WorkoutDayEntity],
        aiExplanation: String,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.startDate = startDate
        self.endDate = endDate
        self.goalRawValue = goal.rawValue
        self.sourceRawValue = source.rawValue
        self.days = days
        self.aiExplanation = aiExplanation
        self.createdAt = createdAt
    }

    var goal: FitnessGoal { FitnessGoal(rawValue: goalRawValue) ?? .bodyShape }
    var source: PlanSource { PlanSource(rawValue: sourceRawValue) ?? .localRule }
}

@Model
final class WorkoutDayEntity: Identifiable {
    @Attribute(.unique) var id: UUID
    var date: Date
    var title: String
    var focusRawValues: [String]
    var estimatedMinutes: Int
    var statusRawValue: String
    @Relationship(deleteRule: .cascade) var exercises: [PlannedExerciseEntity]
    var warmupSuggestion: String
    var cooldownSuggestion: String

    init(
        id: UUID = UUID(),
        date: Date,
        title: String,
        focus: [MuscleGroup],
        estimatedMinutes: Int,
        status: WorkoutDayStatus = .notStarted,
        exercises: [PlannedExerciseEntity],
        warmupSuggestion: String,
        cooldownSuggestion: String
    ) {
        self.id = id
        self.date = date
        self.title = title
        self.focusRawValues = focus.map(\.rawValue)
        self.estimatedMinutes = estimatedMinutes
        self.statusRawValue = status.rawValue
        self.exercises = exercises
        self.warmupSuggestion = warmupSuggestion
        self.cooldownSuggestion = cooldownSuggestion
    }

    var focus: [MuscleGroup] { focusRawValues.compactMap(MuscleGroup.init(rawValue:)) }
    var status: WorkoutDayStatus { WorkoutDayStatus(rawValue: statusRawValue) ?? .notStarted }
}

@Model
final class PlannedExerciseEntity: Identifiable {
    @Attribute(.unique) var id: UUID
    var exerciseID: UUID
    var name: String
    var order: Int
    var sets: Int
    var reps: Int
    var durationSeconds: Int?
    var restSeconds: Int
    var targetWeightKg: Double?
    var muscleGroupRawValues: [String]
    var equipmentRawValues: [String]

    init(
        id: UUID = UUID(),
        exerciseID: UUID,
        name: String,
        order: Int,
        sets: Int,
        reps: Int,
        durationSeconds: Int? = nil,
        restSeconds: Int = 75,
        targetWeightKg: Double? = nil,
        muscleGroups: [MuscleGroup],
        equipment: [Equipment]
    ) {
        self.id = id
        self.exerciseID = exerciseID
        self.name = name
        self.order = order
        self.sets = sets
        self.reps = reps
        self.durationSeconds = durationSeconds
        self.restSeconds = restSeconds
        self.targetWeightKg = targetWeightKg
        self.muscleGroupRawValues = muscleGroups.map(\.rawValue)
        self.equipmentRawValues = equipment.map(\.rawValue)
    }

    var muscleGroups: [MuscleGroup] { muscleGroupRawValues.compactMap(MuscleGroup.init(rawValue:)) }
    var equipment: [Equipment] { equipmentRawValues.compactMap(Equipment.init(rawValue:)) }
}

@Model
final class WorkoutSessionEntity: Identifiable {
    @Attribute(.unique) var id: UUID
    var planDayID: UUID?
    var title: String
    var startedAt: Date
    var endedAt: Date?
    var durationSeconds: Int
    var rpe: Int?
    var totalVolume: Double
    var healthKitWorkoutID: UUID?
    @Relationship(deleteRule: .cascade) var exerciseLogs: [ExerciseLogEntity]

    init(
        id: UUID = UUID(),
        planDayID: UUID? = nil,
        title: String,
        startedAt: Date = Date(),
        endedAt: Date? = nil,
        durationSeconds: Int = 0,
        rpe: Int? = nil,
        totalVolume: Double = 0,
        healthKitWorkoutID: UUID? = nil,
        exerciseLogs: [ExerciseLogEntity] = []
    ) {
        self.id = id
        self.planDayID = planDayID
        self.title = title
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.durationSeconds = durationSeconds
        self.rpe = rpe
        self.totalVolume = totalVolume
        self.healthKitWorkoutID = healthKitWorkoutID
        self.exerciseLogs = exerciseLogs
    }

    var completedSetCount: Int {
        exerciseLogs.flatMap(\.sets).filter(\.isCompleted).count
    }
}

@Model
final class ExerciseLogEntity: Identifiable {
    @Attribute(.unique) var id: UUID
    var exerciseID: UUID
    var exerciseName: String
    var order: Int
    var skippedReasonRawValue: String?
    @Relationship(deleteRule: .cascade) var sets: [SetLogEntity]

    init(
        id: UUID = UUID(),
        exerciseID: UUID,
        exerciseName: String,
        order: Int,
        skippedReason: SkipReason? = nil,
        sets: [SetLogEntity] = []
    ) {
        self.id = id
        self.exerciseID = exerciseID
        self.exerciseName = exerciseName
        self.order = order
        self.skippedReasonRawValue = skippedReason?.rawValue
        self.sets = sets
    }

    var skippedReason: SkipReason? {
        guard let skippedReasonRawValue else { return nil }
        return SkipReason(rawValue: skippedReasonRawValue)
    }
}

@Model
final class SetLogEntity: Identifiable {
    @Attribute(.unique) var id: UUID
    var setIndex: Int
    var weightKg: Double?
    var reps: Int?
    var durationSeconds: Int?
    var isCompleted: Bool

    init(
        id: UUID = UUID(),
        setIndex: Int,
        weightKg: Double? = nil,
        reps: Int? = nil,
        durationSeconds: Int? = nil,
        isCompleted: Bool = false
    ) {
        self.id = id
        self.setIndex = setIndex
        self.weightKg = weightKg
        self.reps = reps
        self.durationSeconds = durationSeconds
        self.isCompleted = isCompleted
    }

    var volume: Double {
        guard isCompleted, let reps else { return 0 }
        return (weightKg ?? 0) * Double(reps)
    }
}
