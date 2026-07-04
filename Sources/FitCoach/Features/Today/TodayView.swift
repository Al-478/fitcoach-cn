import SwiftUI

enum TodayState {
    case loading
    case noProfile
    case ready(day: WorkoutDayEntity, health: HealthSummary, advice: String)
    case rest(day: WorkoutDayEntity, health: HealthSummary, advice: String)
    case failed(String)
}

@MainActor
@Observable
final class TodayViewModel {
    var state: TodayState = .loading
    var isGenerating = false
    var selectedDay: WorkoutDayEntity?

    private let profileRepository: UserProfileRepositoryProtocol
    private let planRepository: WorkoutPlanRepositoryProtocol
    private let planGenerationService: PlanGenerationServiceProtocol
    private let healthKitService: HealthKitServiceProtocol
    private let aiService: AIServiceProtocol
    private let sessionRepository: WorkoutSessionRepositoryProtocol
    private let analyticsService: AnalyticsServiceProtocol

    init(
        profileRepository: UserProfileRepositoryProtocol,
        planRepository: WorkoutPlanRepositoryProtocol,
        planGenerationService: PlanGenerationServiceProtocol,
        healthKitService: HealthKitServiceProtocol,
        aiService: AIServiceProtocol,
        sessionRepository: WorkoutSessionRepositoryProtocol,
        analyticsService: AnalyticsServiceProtocol
    ) {
        self.profileRepository = profileRepository
        self.planRepository = planRepository
        self.planGenerationService = planGenerationService
        self.healthKitService = healthKitService
        self.aiService = aiService
        self.sessionRepository = sessionRepository
        self.analyticsService = analyticsService
    }

    func load() async {
        state = .loading
        do {
            guard let profile = try await profileRepository.currentProfile() else {
                state = .noProfile
                return
            }
            if try await planRepository.currentPlan() == nil {
                isGenerating = true
                let plan = try await planGenerationService.generatePlan(for: profile)
                try await planRepository.save(plan)
                analyticsService.track(.planGenerated)
                isGenerating = false
            }
            let health = (try? await healthKitService.fetchTodaySummary()) ?? .empty
            guard let day = try await planRepository.todayWorkout(on: Date()) else {
                state = .failed("今天没有找到训练计划。")
                return
            }
            let advice = day.status == .rest ? "今天是恢复日，做一点轻活动就很好。" : "AI 建议先热身，再保留两次余力完成主训练。"
            selectedDay = day
            state = day.status == .rest ? .rest(day: day, health: health, advice: advice) : .ready(day: day, health: health, advice: advice)
        } catch {
            isGenerating = false
            state = .failed("今日训练加载失败，请稍后再试。")
        }
    }

    func trackStart(day: WorkoutDayEntity) {
        analyticsService.track(.workoutStarted, parameters: [
            "plan_day": day.title,
            "estimated_minutes": "\(day.estimatedMinutes)"
        ])
    }
}

struct TodayView: View {
    @State var viewModel: TodayViewModel
    @State private var playerDay: WorkoutDayEntity?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: FCSpacing.md) {
                header
                content
            }
            .padding(FCSpacing.md)
        }
        .background(FCColor.pageBackground.ignoresSafeArea())
        .navigationDestination(isPresented: Binding(
            get: { playerDay != nil },
            set: { isPresented in
                if !isPresented { playerDay = nil }
            }
        )) {
            if let day = playerDay {
                WorkoutPlayerView(viewModel: WorkoutPlayerViewModel(
                    day: day,
                    sessionRepository: viewModel.sessionRepositoryForPlayer,
                    healthKitService: viewModel.healthKitServiceForPlayer,
                    analyticsService: viewModel.analyticsServiceForPlayer
                ))
            }
        }
        .task { await viewModel.load() }
        .refreshable { await viewModel.load() }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: FCSpacing.xs) {
            Text("AI 已完成今日判断")
                .font(.subheadline)
                .foregroundStyle(FCColor.primary)
            Text("今日训练")
                .font(.largeTitle.bold())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView(viewModel.isGenerating ? "正在生成 7 天计划" : "正在加载")
                .frame(maxWidth: .infinity, minHeight: 220)
        case .noProfile:
            EmptyStateView(title: "先完成评估", message: "用 2 分钟生成你的训练计划。")
        case .ready(let day, let health, let advice):
            WorkoutCard(
                title: day.title,
                minutes: day.estimatedMinutes,
                focus: day.focus,
                exerciseCount: day.exercises.count,
                aiAdvice: advice,
                actionTitle: "开始训练"
            ) {
                viewModel.trackStart(day: day)
                playerDay = day
            }
            HealthSummaryGrid(summary: health)
            AIInsightCard(score: 74, title: "今日决策", message: advice)
            ExercisePreviewList(exercises: day.exercises)
        case .rest(let day, let health, let advice):
            WorkoutCard(
                title: day.title,
                minutes: day.estimatedMinutes,
                focus: day.focus,
                exerciseCount: 0,
                aiAdvice: advice,
                actionTitle: "做 10 分钟拉伸"
            ) {
                viewModel.trackStart(day: day)
                playerDay = day
            }
            HealthSummaryGrid(summary: health)
        case .failed(let message):
            EmptyStateView(title: "加载失败", message: message, buttonTitle: "重试") {
                Task { await viewModel.load() }
            }
        }
    }
}

extension TodayViewModel {
    var sessionRepositoryForPlayer: WorkoutSessionRepositoryProtocol { sessionRepository }
    var healthKitServiceForPlayer: HealthKitServiceProtocol { healthKitService }
    var analyticsServiceForPlayer: AnalyticsServiceProtocol { analyticsService }
}

struct HealthSummaryGrid: View {
    let summary: HealthSummary

    var body: some View {
        VStack(alignment: .leading, spacing: FCSpacing.sm) {
            Text("今日活动")
                .font(.headline)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 10)], spacing: 10) {
                MetricTile(title: "步数", value: "\(summary.stepCount)", unit: "步", hint: summary.isAuthorized ? "活动量正常" : "未授权", systemImage: "figure.walk")
                MetricTile(title: "能量", value: String(format: "%.0f", summary.activeEnergyKcal), unit: "千卡", hint: "不影响训练记录", systemImage: "flame")
                MetricTile(title: "心率", value: summary.heartRate.map { String(format: "%.0f", $0) } ?? "--", unit: "次/分", hint: "仅作参考", systemImage: "heart")
            }
        }
    }
}

struct AIInsightCard: View {
    let score: Int
    let title: String
    let message: String

    var body: some View {
        HStack(alignment: .center, spacing: FCSpacing.md) {
            VStack(alignment: .leading, spacing: FCSpacing.xs) {
                Text(title)
                    .font(.headline)
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(FCColor.textSecondary)
            }
            Spacer()
            Text("\(score)")
                .font(.title.bold().monospacedDigit())
                .foregroundStyle(.white)
                .frame(width: 64, height: 64)
                .background(FCColor.primary)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .accessibilityLabel("恢复分 \(score)")
        }
        .fcCard()
    }
}

struct ExercisePreviewList: View {
    let exercises: [PlannedExerciseEntity]

    var body: some View {
        VStack(alignment: .leading, spacing: FCSpacing.sm) {
            Text("动作预览")
                .font(.headline)
            ForEach(exercises.sorted(by: { $0.order < $1.order })) { exercise in
                HStack {
                    Text("\(exercise.order)")
                        .font(.headline.monospacedDigit())
                        .foregroundStyle(.white)
                        .frame(width: 34, height: 34)
                        .background(FCColor.primary)
                        .clipShape(Circle())
                    VStack(alignment: .leading) {
                        Text(exercise.name)
                            .font(.subheadline.weight(.semibold))
                        Text("\(exercise.sets) 组 · \(exercise.reps) 次")
                            .font(.caption)
                            .foregroundStyle(FCColor.textSecondary)
                    }
                    Spacer()
                }
                .fcCard()
            }
        }
    }
}
