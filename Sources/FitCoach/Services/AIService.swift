import Foundation

enum AIError: Error {
    case remoteFailed
    case unsafeContent
}

struct SafetyFilter {
    private let riskyTerms = ["治疗", "诊断", "止痛药", "极端节食", "断食七天", "带伤硬练", "疼痛也坚持"]

    func validate(_ text: String) throws -> String {
        if riskyTerms.contains(where: text.contains) {
            throw AIError.unsafeContent
        }
        if text.contains("疼") || text.contains("受伤") || text.contains("不适") {
            return "如果出现疼痛或明显不适，请停止训练，并考虑咨询医生或线下专业教练。"
        }
        return text
    }

    func sanitizedHealthSummary(_ summary: HealthSummary) -> [String: String] {
        [
            "activityLevel": summary.stepCount > 6000 ? "今日活动量正常" : "今日活动量偏低",
            "authorization": summary.isAuthorized ? "已授权" : "未授权"
        ]
    }
}

enum LocalAdviceTemplate {
    static func planExplanation(profile: UserProfileEntity) -> String {
        "已根据你的目标、经验和可用器械生成基础计划。今天先把动作做稳，保留一点余力。"
    }

    static func workoutReview(session: WorkoutSessionEntity, rpe: Int) -> WorkoutReview {
        let completedSets = session.completedSetCount
        return WorkoutReview(
            summary: "本次完成 \(completedSets) 组，主观疲劳 \(rpe)/10，训练记录已保存。",
            nextSuggestion: rpe >= 8 ? "下次建议略微降低训练量，优先恢复。" : "下次可以维持节奏，小幅增加重复次数。"
        )
    }

    static func replacements(for exercise: ExerciseEntity) -> [ExerciseSuggestion] {
        [ExerciseSuggestion(name: "弹力带划船", reason: "目标肌群接近，器械要求低，适合作为备用动作。")]
    }
}

final class AIService: AIServiceProtocol {
    private let client: AIClientProtocol
    private let safetyFilter: SafetyFilter

    init(client: AIClientProtocol, safetyFilter: SafetyFilter) {
        self.client = client
        self.safetyFilter = safetyFilter
    }

    func explainPlan(profile: UserProfileEntity) async -> String {
        do {
            let input = PlanExplanationInput(
                goal: profile.goal.title,
                experience: profile.experience.title,
                equipment: profile.equipment.map(\.title),
                weeklyFrequency: profile.weeklyFrequency
            )
            return try safetyFilter.validate(try await client.generatePlanExplanation(input: input))
        } catch {
            return LocalAdviceTemplate.planExplanation(profile: profile)
        }
    }

    func reviewWorkout(session: WorkoutSessionEntity, rpe: Int) async -> WorkoutReview {
        do {
            let review = try await client.generateWorkoutReview(input: WorkoutReviewInput(
                durationMinutes: max(1, session.durationSeconds / 60),
                completedSets: session.completedSetCount,
                totalVolume: session.totalVolume,
                rpe: rpe
            ))
            return WorkoutReview(
                summary: try safetyFilter.validate(review.summary),
                nextSuggestion: try safetyFilter.validate(review.nextSuggestion)
            )
        } catch {
            return LocalAdviceTemplate.workoutReview(session: session, rpe: rpe)
        }
    }

    func suggestReplacement(for exercise: ExerciseEntity, availableEquipment: [Equipment], feedback: String) async -> [ExerciseSuggestion] {
        do {
            let suggestions = try await client.suggestExerciseReplacement(input: ReplacementInput(
                exerciseName: exercise.name,
                targetMuscles: exercise.muscleGroups.map(\.title),
                availableEquipment: availableEquipment.map(\.title),
                userFeedback: feedback
            ))
            return try suggestions.map { suggestion in
                ExerciseSuggestion(name: try safetyFilter.validate(suggestion.name), reason: try safetyFilter.validate(suggestion.reason))
            }
        } catch {
            return LocalAdviceTemplate.replacements(for: exercise)
        }
    }
}
