import Foundation

struct PlanConstraints: Equatable {
    let goal: FitnessGoal
    let experience: ExperienceLevel
    let weeklyFrequency: Int
    let sessionMinutes: Int
    let location: TrainingLocation
    let equipment: [Equipment]
    let limitations: [String]
}

struct PlanConstraintBuilder {
    func build(from profile: UserProfileEntity) -> PlanConstraints {
        PlanConstraints(
            goal: profile.goal,
            experience: profile.experience,
            weeklyFrequency: profile.weeklyFrequency,
            sessionMinutes: profile.sessionMinutes,
            location: profile.trainingLocation,
            equipment: profile.equipment.isEmpty ? [.bodyweight] : profile.equipment,
            limitations: profile.limitations
        )
    }
}

struct WorkoutTemplate: Equatable {
    let title: String
    let focus: [MuscleGroup]
    let isRest: Bool
}

struct WorkoutTemplateSelector {
    func templates(for constraints: PlanConstraints) -> [WorkoutTemplate] {
        let activeDays = max(2, min(constraints.weeklyFrequency, 6))
        let base: [WorkoutTemplate] = [
            WorkoutTemplate(title: "上肢稳定训练", focus: [.chest, .back, .shoulders], isRest: false),
            WorkoutTemplate(title: "恢复拉伸", focus: [.mobility, .core], isRest: true),
            WorkoutTemplate(title: "下肢与核心", focus: [.legs, .glutes, .core], isRest: false),
            WorkoutTemplate(title: "轻活动恢复", focus: [.mobility, .fullBody], isRest: true),
            WorkoutTemplate(title: "全身循环训练", focus: [.fullBody, .core], isRest: false),
            WorkoutTemplate(title: "背部和手臂", focus: [.back, .arms], isRest: false),
            WorkoutTemplate(title: "休息与散步", focus: [.mobility], isRest: true)
        ]

        return base.enumerated().map { index, template in
            if index < activeDays {
                template
            } else {
                WorkoutTemplate(title: template.title, focus: template.focus, isRest: true)
            }
        }
    }
}

struct ExerciseMatcher {
    func match(
        exercises: [ExerciseEntity],
        focus: [MuscleGroup],
        equipment: [Equipment],
        limit: Int,
        safetyPolicy: SafetyPolicy,
        constraints: PlanConstraints
    ) -> [ExerciseEntity] {
        let allowedEquipment = Set(equipment)
        let focusSet = Set(focus)
        return exercises
            .filter { exercise in
                !Set(exercise.muscleGroups).isDisjoint(with: focusSet)
                && !Set(exercise.equipment).isDisjoint(with: allowedEquipment)
                && safetyPolicy.isExerciseAllowed(exercise, constraints: constraints)
            }
            .sorted { lhs, rhs in
                lhs.difficulty.rawValue < rhs.difficulty.rawValue
            }
            .prefix(limit)
            .map { $0 }
    }
}

struct SafetyPolicy {
    func isExerciseAllowed(_ exercise: ExerciseEntity, constraints: PlanConstraints) -> Bool {
        let limitations = constraints.limitations.joined(separator: " ")
        if constraints.experience == .beginner && exercise.difficulty == .hard {
            return false
        }
        if limitations.contains("膝") && exercise.isHighImpact {
            return false
        }
        if limitations.contains("腰") || limitations.contains("背") {
            let riskyNames = ["硬拉", "摆动", "杠铃划船", "早安"]
            if riskyNames.contains(where: exercise.name.contains) {
                return false
            }
        }
        if limitations.contains("肩") {
            let riskyNames = ["杠铃推举", "窄距俯卧撑", "引体向上"]
            if riskyNames.contains(where: exercise.name.contains) {
                return false
            }
        }
        if constraints.equipment == [.bodyweight] {
            return exercise.equipment.contains(.bodyweight) || exercise.equipment.contains(.yogaMat)
        }
        return true
    }

    func maxExercises(for experience: ExperienceLevel) -> Int {
        experience.maxMainExercises
    }

    func nextVolumeMultiplier(recentRPE: [Int]) -> Double {
        recentRPE.suffix(2).allSatisfy { $0 >= 8 } ? 0.85 : 1.0
    }
}

@MainActor
final class PlanGenerationService: PlanGenerationServiceProtocol {
    private let exerciseRepository: ExerciseRepositoryProtocol
    private let aiService: AIServiceProtocol
    private let safetyPolicy: SafetyPolicy
    private let constraintBuilder = PlanConstraintBuilder()
    private let templateSelector = WorkoutTemplateSelector()
    private let matcher = ExerciseMatcher()
    private let calendar: Calendar

    init(
        exerciseRepository: ExerciseRepositoryProtocol,
        aiService: AIServiceProtocol,
        safetyPolicy: SafetyPolicy,
        calendar: Calendar = .current
    ) {
        self.exerciseRepository = exerciseRepository
        self.aiService = aiService
        self.safetyPolicy = safetyPolicy
        self.calendar = calendar
    }

    func generatePlan(for profile: UserProfileEntity) async throws -> WorkoutPlanEntity {
        try await exerciseRepository.seedIfNeeded()
        let constraints = constraintBuilder.build(from: profile)
        let exercises = try await exerciseRepository.allExercises()
        let templates = templateSelector.templates(for: constraints)
        let start = calendar.startOfDay(for: Date())
        let explanation = await aiService.explainPlan(profile: profile)

        let days = templates.enumerated().map { offset, template in
            let date = calendar.date(byAdding: .day, value: offset, to: start) ?? start
            if template.isRest {
                return WorkoutDayEntity(
                    date: date,
                    title: template.title,
                    focus: template.focus,
                    estimatedMinutes: min(20, constraints.sessionMinutes),
                    status: .rest,
                    exercises: [],
                    warmupSuggestion: "散步 5 分钟，活动肩颈和髋部。",
                    cooldownSuggestion: "做 5 分钟舒缓拉伸，保持呼吸平稳。"
                )
            }

            let selected = matcher.match(
                exercises: exercises,
                focus: template.focus,
                equipment: constraints.equipment,
                limit: safetyPolicy.maxExercises(for: constraints.experience),
                safetyPolicy: safetyPolicy,
                constraints: constraints
            )

            let planned = selected.enumerated().map { index, exercise in
                PlannedExerciseEntity(
                    exerciseID: exercise.id,
                    name: exercise.name,
                    order: index + 1,
                    sets: constraints.experience == .beginner ? 2 : 3,
                    reps: exercise.muscleGroups.contains(.mobility) ? 40 : 10,
                    durationSeconds: exercise.muscleGroups.contains(.mobility) ? 40 : nil,
                    restSeconds: constraints.experience == .advanced ? 90 : 75,
                    targetWeightKg: exercise.equipment.contains(.bodyweight) ? nil : 5,
                    muscleGroups: exercise.muscleGroups,
                    equipment: exercise.equipment
                )
            }

            return WorkoutDayEntity(
                date: date,
                title: title(for: constraints.goal, fallback: template.title),
                focus: template.focus,
                estimatedMinutes: constraints.sessionMinutes,
                exercises: planned,
                warmupSuggestion: "先做 4 到 6 分钟关节活动和轻量热身。",
                cooldownSuggestion: "训练后做胸背、髋部和肩颈拉伸。"
            )
        }

        let end = calendar.date(byAdding: .day, value: 6, to: start) ?? start
        return WorkoutPlanEntity(
            startDate: start,
            endDate: end,
            goal: profile.goal,
            source: .aiAssisted,
            days: days,
            aiExplanation: explanation
        )
    }

    private func title(for goal: FitnessGoal, fallback: String) -> String {
        switch goal {
        case .fatLoss: "低压力燃脂训练"
        case .muscleGain: "力量增长训练"
        case .bodyShape: fallback
        case .endurance: "体能提升训练"
        case .wellness: "健康活力训练"
        }
    }
}
