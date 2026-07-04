import SwiftUI

struct SetRecord: Identifiable, Equatable {
    let id = UUID()
    var index: Int
    var weightKg: Double
    var reps: Int
    var isCompleted: Bool
}

@MainActor
@Observable
final class WorkoutPlayerViewModel {
    let day: WorkoutDayEntity
    private let sessionRepository: WorkoutSessionRepositoryProtocol
    private let healthKitService: HealthKitServiceProtocol
    private let analyticsService: AnalyticsServiceProtocol
    var exerciseIndex = 0
    var setRecords: [SetRecord] = []
    private var setRecordsByExerciseID: [UUID: [SetRecord]] = [:]
    private var skippedReasonsByExerciseID: [UUID: SkipReason] = [:]
    var restRemainingSeconds = 0
    var showEndConfirmation = false
    var completedSession: WorkoutSessionEntity?
    var errorMessage: String?

    init(
        day: WorkoutDayEntity,
        sessionRepository: WorkoutSessionRepositoryProtocol = InMemoryWorkoutSessionRepository(),
        healthKitService: HealthKitServiceProtocol = MockHealthKitService(),
        analyticsService: AnalyticsServiceProtocol = MockAnalyticsService()
    ) {
        self.day = day
        self.sessionRepository = sessionRepository
        self.healthKitService = healthKitService
        self.analyticsService = analyticsService
        loadCurrentExerciseSets()
    }

    var currentExercise: PlannedExerciseEntity? {
        sortedExercises.indices.contains(exerciseIndex) ? sortedExercises[exerciseIndex] : nil
    }

    var sortedExercises: [PlannedExerciseEntity] {
        day.exercises.sorted { $0.order < $1.order }
    }

    var progressText: String {
        "\(min(exerciseIndex + 1, max(sortedExercises.count, 1))) / \(max(sortedExercises.count, 1))"
    }

    func loadCurrentExerciseSets() {
        guard let exercise = currentExercise else {
            setRecords = []
            return
        }
        if let existing = setRecordsByExerciseID[exercise.id] {
            setRecords = existing
            return
        }
        setRecords = (1...max(exercise.sets, 1)).map {
            SetRecord(index: $0, weightKg: exercise.targetWeightKg ?? 0, reps: exercise.reps, isCompleted: false)
        }
        setRecordsByExerciseID[exercise.id] = setRecords
    }

    private func persistCurrentSetRecords() {
        guard let exercise = currentExercise else { return }
        setRecordsByExerciseID[exercise.id] = setRecords
    }

    func completeSet(_ record: SetRecord) {
        guard let index = setRecords.firstIndex(where: { $0.id == record.id }) else { return }
        setRecords[index].isCompleted.toggle()
        persistCurrentSetRecords()
        restRemainingSeconds = currentExercise?.restSeconds ?? 75
    }

    func nextExercise() {
        guard exerciseIndex < sortedExercises.count - 1 else {
            persistCurrentSetRecords()
            showEndConfirmation = true
            return
        }
        persistCurrentSetRecords()
        exerciseIndex += 1
        loadCurrentExerciseSets()
    }

    func previousExercise() {
        persistCurrentSetRecords()
        exerciseIndex = max(0, exerciseIndex - 1)
        loadCurrentExerciseSets()
    }

    func skip(reason: SkipReason) {
        if let exercise = currentExercise {
            skippedReasonsByExerciseID[exercise.id] = reason
        }
        nextExercise()
    }

    func tickRest() {
        restRemainingSeconds = max(0, restRemainingSeconds - 1)
    }

    func buildSession(rpe: Int?) -> WorkoutSessionEntity {
        persistCurrentSetRecords()
        var logs: [ExerciseLogEntity] = []
        for exercise in sortedExercises {
            let records = setRecordsByExerciseID[exercise.id] ?? (1...exercise.sets).map {
                SetRecord(index: $0, weightKg: exercise.targetWeightKg ?? 0, reps: exercise.reps, isCompleted: false)
            }
            let sets = records.map {
                SetLogEntity(setIndex: $0.index, weightKg: $0.weightKg, reps: $0.reps, isCompleted: $0.isCompleted)
            }
            logs.append(ExerciseLogEntity(
                exerciseID: exercise.exerciseID,
                exerciseName: exercise.name,
                order: exercise.order,
                skippedReason: skippedReasonsByExerciseID[exercise.id],
                sets: sets
            ))
        }
        let session = WorkoutSessionEntity(
            planDayID: day.id,
            title: day.title,
            startedAt: Date().addingTimeInterval(-Double(day.estimatedMinutes * 60)),
            endedAt: Date(),
            durationSeconds: day.estimatedMinutes * 60,
            rpe: rpe,
            exerciseLogs: logs
        )
        session.totalVolume = WorkoutVolumeCalculator.totalVolume(for: session)
        return session
    }

    func finishWorkout(rpe: Int?) async {
        let session = buildSession(rpe: rpe)
        do {
            try await sessionRepository.save(session)
            try? await healthKitService.saveWorkout(session)
            analyticsService.track(.workoutCompleted, parameters: [
                "duration": "\(session.durationSeconds)",
                "volume": "\(session.totalVolume)",
                "rpe": "\(rpe ?? 0)"
            ])
            completedSession = session
        } catch {
            errorMessage = "训练保存失败，请重试。"
            completedSession = session
        }
    }
}

struct WorkoutPlayerView: View {
    @State var viewModel: WorkoutPlayerViewModel
    @State private var showSummary = false
    @State private var rpe = 6

    var body: some View {
        @Bindable var bindableViewModel = viewModel
        VStack(spacing: FCSpacing.md) {
            if let exercise = viewModel.currentExercise {
                HStack {
                    Text("第 \(viewModel.progressText) 个动作")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(FCColor.primary)
                    Spacer()
                    Button("结束") { viewModel.showEndConfirmation = true }
                        .foregroundStyle(FCColor.danger)
                }

                ProgressView(value: Double(viewModel.exerciseIndex + 1), total: Double(max(viewModel.sortedExercises.count, 1)))
                    .tint(FCColor.primary)

                VStack(alignment: .leading, spacing: FCSpacing.sm) {
                    Text(exercise.name)
                        .font(.largeTitle.bold())
                    Text(exercise.muscleGroups.map(\.title).joined(separator: "、"))
                        .foregroundStyle(FCColor.textSecondary)
                    SecondaryButton(title: "查看动作说明", systemImage: "info.circle") {}
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .fcCard()

                SetRecordTable(viewModel: viewModel)
                RestTimerView(seconds: viewModel.restRemainingSeconds) {
                    viewModel.restRemainingSeconds = 0
                }

                HStack {
                    SecondaryButton(title: "上一个") { viewModel.previousExercise() }
                    Menu("跳过") {
                        ForEach(SkipReason.allCases) { reason in
                            Button(reason.title) { viewModel.skip(reason: reason) }
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(FCColor.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    PrimaryButton(title: "下一个") { viewModel.nextExercise() }
                }
            } else {
                EmptyStateView(title: "恢复训练", message: "今天是休息日，可以做 10 分钟拉伸。", buttonTitle: "完成") {
                    Task {
                        await viewModel.finishWorkout(rpe: rpe)
                        showSummary = true
                    }
                }
            }
        }
        .padding(FCSpacing.md)
        .background(FCColor.pageBackground.ignoresSafeArea())
        .navigationTitle("训练执行")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .confirmationDialog("确认结束训练？", isPresented: $bindableViewModel.showEndConfirmation) {
            Button("结束并进入总结", role: .destructive) {
                Task {
                    await viewModel.finishWorkout(rpe: rpe)
                    showSummary = true
                }
            }
            Button("继续训练", role: .cancel) {}
        }
        .navigationDestination(isPresented: $showSummary) {
            WorkoutSummaryView(viewModel: WorkoutSummaryViewModel(session: viewModel.completedSession, initialRPE: rpe))
        }
    }
}

private struct SetRecordTable: View {
    let viewModel: WorkoutPlayerViewModel

    var body: some View {
        VStack(spacing: FCSpacing.xs) {
            ForEach(viewModel.setRecords) { record in
                HStack {
                    Text("第 \(record.index) 组")
                        .font(.subheadline.weight(.semibold))
                    Spacer()
                    Text("\(record.weightKg, specifier: "%.1f") kg")
                        .font(.subheadline.monospacedDigit())
                    Text("\(record.reps) 次")
                        .font(.subheadline.monospacedDigit())
                    Button(record.isCompleted ? "已完成" : "完成") {
                        viewModel.completeSet(record)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(record.isCompleted ? .green : FCColor.primary)
                    .accessibilityLabel("完成第 \(record.index) 组")
                }
                .padding(.vertical, 6)
            }
        }
        .fcCard()
    }
}

private struct RestTimerView: View {
    let seconds: Int
    let skip: () -> Void

    var body: some View {
        VStack(spacing: FCSpacing.sm) {
            Text("组间休息")
                .foregroundStyle(FCColor.textSecondary)
            Text(timeText)
                .font(.system(size: 48, weight: .bold, design: .monospaced))
            SecondaryButton(title: "跳过休息", systemImage: "forward.fill", action: skip)
        }
        .fcCard()
    }

    private var timeText: String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}

@MainActor
@Observable
final class WorkoutSummaryViewModel {
    var session: WorkoutSessionEntity?
    var rpe: Int
    var review: WorkoutReview?

    init(session: WorkoutSessionEntity?, initialRPE: Int) {
        self.session = session
        self.rpe = initialRPE
    }

    func applyRPE() {
        session?.rpe = rpe
    }
}

struct WorkoutSummaryView: View {
    @State var viewModel: WorkoutSummaryViewModel

    var body: some View {
        @Bindable var bindableViewModel = viewModel
        ScrollView {
            VStack(alignment: .leading, spacing: FCSpacing.md) {
                Text("训练总结")
                    .font(.largeTitle.bold())
                if let session = viewModel.session {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 10)], spacing: 10) {
                        MetricTile(title: "训练时长", value: "\(session.durationSeconds / 60)", unit: "分钟", hint: "已保存", systemImage: "clock")
                        MetricTile(title: "完成组数", value: "\(session.completedSetCount)", unit: "组", hint: "包含跳过记录", systemImage: "checkmark.circle")
                        MetricTile(title: "总容量", value: String(format: "%.0f", session.totalVolume), unit: "kg", hint: "重量 x 次数", systemImage: "scalemass")
                    }
                    VStack(alignment: .leading) {
                        Text("主观疲劳 RPE")
                            .font(.headline)
                        Picker("RPE", selection: $bindableViewModel.rpe) {
                            ForEach(1...10, id: \.self) { value in
                                Text("\(value)").tag(value)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .fcCard()
                    AIInsightCard(score: viewModel.rpe * 10, title: "下次建议", message: viewModel.rpe >= 8 ? "这次偏累，下次建议降低一点训练量。" : "强度合适，下次可以维持节奏。")
                } else {
                    EmptyStateView(title: "暂无总结", message: "训练结束后会在这里看到复盘。")
                }
            }
            .padding(FCSpacing.md)
        }
        .background(FCColor.pageBackground.ignoresSafeArea())
        .onChange(of: viewModel.rpe) { _, _ in viewModel.applyRPE() }
    }
}
