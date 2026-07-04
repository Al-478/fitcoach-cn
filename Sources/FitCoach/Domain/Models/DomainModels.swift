import Foundation

enum FitnessGoal: String, CaseIterable, Identifiable, Codable {
    case fatLoss
    case muscleGain
    case bodyShape
    case endurance
    case wellness

    var id: String { rawValue }

    var title: String {
        switch self {
        case .fatLoss: "减脂"
        case .muscleGain: "增肌"
        case .bodyShape: "塑形"
        case .endurance: "提升体能"
        case .wellness: "保持健康"
        }
    }
}

enum Gender: String, CaseIterable, Identifiable, Codable {
    case male
    case female
    case other
    case undisclosed

    var id: String { rawValue }

    var title: String {
        switch self {
        case .male: "男"
        case .female: "女"
        case .other: "其他"
        case .undisclosed: "不透露"
        }
    }
}

enum ExperienceLevel: String, CaseIterable, Identifiable, Codable {
    case beginner
    case novice
    case intermediate
    case advanced

    var id: String { rawValue }

    var title: String {
        switch self {
        case .beginner: "新手"
        case .novice: "初级"
        case .intermediate: "中级"
        case .advanced: "高级"
        }
    }

    var maxMainExercises: Int {
        switch self {
        case .beginner: 5
        case .novice: 6
        case .intermediate: 7
        case .advanced: 8
        }
    }
}

enum TrainingLocation: String, CaseIterable, Identifiable, Codable {
    case home
    case gym
    case office
    case outdoor

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: "家"
        case .gym: "健身房"
        case .office: "办公室"
        case .outdoor: "户外"
        }
    }
}

enum Equipment: String, CaseIterable, Identifiable, Codable {
    case bodyweight
    case dumbbell
    case barbell
    case resistanceBand
    case yogaMat
    case machine
    case kettlebell
    case pullUpBar
    case cable
    case bench

    var id: String { rawValue }

    var title: String {
        switch self {
        case .bodyweight: "无器械"
        case .dumbbell: "哑铃"
        case .barbell: "杠铃"
        case .resistanceBand: "弹力带"
        case .yogaMat: "瑜伽垫"
        case .machine: "固定器械"
        case .kettlebell: "壶铃"
        case .pullUpBar: "引体杆"
        case .cable: "绳索"
        case .bench: "训练凳"
        }
    }
}

enum MuscleGroup: String, CaseIterable, Identifiable, Codable {
    case chest
    case back
    case shoulders
    case arms
    case core
    case glutes
    case legs
    case calves
    case fullBody
    case mobility

    var id: String { rawValue }

    var title: String {
        switch self {
        case .chest: "胸"
        case .back: "背"
        case .shoulders: "肩"
        case .arms: "手臂"
        case .core: "核心"
        case .glutes: "臀"
        case .legs: "腿"
        case .calves: "小腿"
        case .fullBody: "全身"
        case .mobility: "活动度"
        }
    }
}

enum ExerciseDifficulty: String, CaseIterable, Identifiable, Codable {
    case easy
    case normal
    case hard

    var id: String { rawValue }

    var title: String {
        switch self {
        case .easy: "简单"
        case .normal: "中等"
        case .hard: "困难"
        }
    }
}

enum PlanSource: String, Codable {
    case localRule
    case aiAssisted
}

enum WorkoutDayStatus: String, Codable {
    case notStarted
    case completed
    case skipped
    case rest

    var title: String {
        switch self {
        case .notStarted: "未开始"
        case .completed: "已完成"
        case .skipped: "已跳过"
        case .rest: "休息"
        }
    }
}

enum SkipReason: String, CaseIterable, Identifiable, Codable {
    case tooHard
    case equipmentUnavailable
    case discomfort
    case noTime

    var id: String { rawValue }

    var title: String {
        switch self {
        case .tooHard: "太难"
        case .equipmentUnavailable: "器械不可用"
        case .discomfort: "身体不适"
        case .noTime: "没时间"
        }
    }
}

struct UserProfileDraft: Equatable {
    var goal: FitnessGoal?
    var gender: Gender = .undisclosed
    var birthYear: Int?
    var heightCm: Double?
    var weightKg: Double?
    var experience: ExperienceLevel?
    var weeklyFrequency: Int = 3
    var sessionMinutes: Int = 30
    var location: TrainingLocation?
    var equipment: Set<Equipment> = [.bodyweight]
    var limitations: [String] = []

    var isValid: Bool {
        goal != nil
        && experience != nil
        && weeklyFrequency > 0
        && sessionMinutes >= 10
        && location != nil
        && !equipment.isEmpty
    }
}

struct HealthSummary: Equatable {
    var stepCount: Int
    var activeEnergyKcal: Double
    var heartRate: Double?
    var bodyMassKg: Double?
    var isAuthorized: Bool

    static let empty = HealthSummary(stepCount: 0, activeEnergyKcal: 0, heartRate: nil, bodyMassKg: nil, isAuthorized: false)
}

struct BodyMassSample: Equatable {
    let date: Date
    let kg: Double
}

enum HealthAuthorizationStatus: Equatable {
    case notDetermined
    case authorized
    case denied
}

struct PlanExplanationInput: Equatable {
    let goal: String
    let experience: String
    let equipment: [String]
    let weeklyFrequency: Int
}

struct WorkoutReviewInput: Equatable {
    let durationMinutes: Int
    let completedSets: Int
    let totalVolume: Double
    let rpe: Int
}

struct WorkoutReview: Equatable {
    let summary: String
    let nextSuggestion: String
}

struct ReplacementInput: Equatable {
    let exerciseName: String
    let targetMuscles: [String]
    let availableEquipment: [String]
    let userFeedback: String
}

struct ExerciseSuggestion: Equatable, Identifiable {
    let id = UUID()
    let name: String
    let reason: String
}

struct InsightSummary: Equatable {
    let weekWorkoutCount: Int
    let weekDurationMinutes: Int
    let weekVolume: Double
    let weeklyCounts: [WeeklyInsightPoint]
    let weeklyVolumes: [WeeklyInsightPoint]
    let explanation: String
}

struct WeeklyInsightPoint: Identifiable, Equatable {
    let id = UUID()
    let weekStart: Date
    let value: Double
}

enum ProEntitlement: Equatable {
    case free
    case pro(expiresAt: Date?)

    var isPro: Bool {
        if case .pro = self { return true }
        return false
    }
}

struct SubscriptionProductInfo: Identifiable, Equatable {
    let id: String
    let title: String
    let priceText: String
    let periodText: String
}

enum PurchaseResult: Equatable {
    case success
    case cancelled
    case pending
}

enum AnalyticsEvent: String {
    case onboardingStarted
    case onboardingCompleted
    case planGenerated
    case workoutStarted
    case workoutCompleted
    case healthPermissionRequested
    case healthPermissionResult
    case aiResponseFailed
    case paywallViewed
    case subscriptionStarted
}
