import SwiftUI

@MainActor
@Observable
final class PlanViewModel {
    var plan: WorkoutPlanEntity?
    var isLoading = false
    var errorMessage: String?

    private let planRepository: WorkoutPlanRepositoryProtocol
    private let profileRepository: UserProfileRepositoryProtocol
    private let planGenerationService: PlanGenerationServiceProtocol

    init(
        planRepository: WorkoutPlanRepositoryProtocol,
        profileRepository: UserProfileRepositoryProtocol,
        planGenerationService: PlanGenerationServiceProtocol
    ) {
        self.planRepository = planRepository
        self.profileRepository = profileRepository
        self.planGenerationService = planGenerationService
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            plan = try await planRepository.currentPlan()
        } catch {
            errorMessage = "计划加载失败。"
        }
    }

    func regenerate() async {
        guard let profile = try? await profileRepository.currentProfile() else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let newPlan = try await planGenerationService.generatePlan(for: profile)
            try await planRepository.save(newPlan)
            plan = newPlan
        } catch {
            errorMessage = "重新生成失败，请稍后再试。"
        }
    }
}

struct PlanView: View {
    @State var viewModel: PlanViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: FCSpacing.md) {
                Text("本周安排")
                    .font(.largeTitle.bold())
                if let plan = viewModel.plan {
                    Text(plan.aiExplanation)
                        .font(.footnote)
                        .foregroundStyle(FCColor.textSecondary)
                        .fcCard()
                    ForEach(plan.days.sorted(by: { $0.date < $1.date })) { day in
                        PlanDayRow(day: day)
                    }
                    PrimaryButton(title: "让 AI 重新编排", systemImage: "sparkles") {
                        Task { await viewModel.regenerate() }
                    }
                } else if viewModel.isLoading {
                    ProgressView("正在加载计划")
                } else {
                    EmptyStateView(title: "暂无计划", message: "完成评估后会自动生成 7 天计划。")
                }
            }
            .padding(FCSpacing.md)
        }
        .background(FCColor.pageBackground.ignoresSafeArea())
        .task { await viewModel.load() }
        .navigationTitle("计划")
    }
}

private struct PlanDayRow: View {
    let day: WorkoutDayEntity

    var body: some View {
        HStack(spacing: FCSpacing.md) {
            VStack {
                Text(day.date.formatted(.dateTime.weekday(.abbreviated)))
                    .font(.caption)
                    .foregroundStyle(FCColor.textSecondary)
                Text(day.date.formatted(.dateTime.day()))
                    .font(.title3.bold().monospacedDigit())
                    .foregroundStyle(FCColor.primary)
            }
            VStack(alignment: .leading, spacing: FCSpacing.xs) {
                Text(day.title)
                    .font(.headline)
                Text(day.focus.map(\.title).joined(separator: "、") + " · \(day.estimatedMinutes) 分钟")
                    .font(.caption)
                    .foregroundStyle(FCColor.textSecondary)
            }
            Spacer()
            Text(day.status.title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(FCColor.primary)
        }
        .fcCard()
    }
}
