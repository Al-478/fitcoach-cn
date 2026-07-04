import SwiftUI

@MainActor
@Observable
final class OnboardingViewModel {
    var draft = UserProfileDraft()
    var step = 0
    var errorMessage: String?
    var isSaving = false

    private let repository: UserProfileRepositoryProtocol
    private let analyticsService: AnalyticsServiceProtocol

    init(repository: UserProfileRepositoryProtocol, analyticsService: AnalyticsServiceProtocol) {
        self.repository = repository
        self.analyticsService = analyticsService
    }

    var canGoNext: Bool {
        switch step {
        case 0: draft.goal != nil
        case 1: draft.experience != nil
        case 2: draft.weeklyFrequency > 0 && draft.sessionMinutes >= 10
        case 3: draft.location != nil && !draft.equipment.isEmpty
        default: true
        }
    }

    var isLastStep: Bool { step >= 4 }

    func start() {
        analyticsService.track(.onboardingStarted)
    }

    func toggleEquipment(_ item: Equipment) {
        if draft.equipment.contains(item) {
            draft.equipment.remove(item)
        } else {
            if item == .bodyweight {
                draft.equipment = [.bodyweight]
            } else {
                draft.equipment.remove(.bodyweight)
                draft.equipment.insert(item)
            }
        }
    }

    func next() {
        guard canGoNext else { return }
        step += 1
    }

    func back() {
        step = max(0, step - 1)
    }

    func complete() async -> Bool {
        guard draft.isValid else {
            errorMessage = "请先完成必填评估项。"
            return false
        }
        isSaving = true
        defer { isSaving = false }
        do {
            _ = try await repository.saveProfile(from: draft)
            analyticsService.track(.onboardingCompleted, parameters: [
                "goal": draft.goal?.rawValue ?? "",
                "level": draft.experience?.rawValue ?? "",
                "frequency": "\(draft.weeklyFrequency)"
            ])
            return true
        } catch {
            errorMessage = "保存评估失败，请稍后再试。"
            return false
        }
    }
}

struct OnboardingFlow: View {
    @State var viewModel: OnboardingViewModel
    let onCompleted: () -> Void

    var body: some View {
        @Bindable var bindableViewModel = viewModel
        NavigationStack {
            VStack(alignment: .leading, spacing: FCSpacing.lg) {
                ProgressView(value: Double(viewModel.step + 1), total: 5)
                    .tint(FCColor.primary)

                Group {
                    switch viewModel.step {
                    case 0: GoalStep(draft: $bindableViewModel.draft)
                    case 1: ExperienceStep(draft: $bindableViewModel.draft)
                    case 2: FrequencyStep(draft: $bindableViewModel.draft)
                    case 3: EquipmentStep(viewModel: viewModel)
                    default: LimitationsStep(draft: $bindableViewModel.draft)
                    }
                }

                Spacer(minLength: FCSpacing.md)

                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(FCColor.danger)
                }

                HStack {
                    if viewModel.step > 0 {
                        SecondaryButton(title: "上一步", systemImage: "chevron.left") {
                            viewModel.back()
                        }
                    }
                    PrimaryButton(
                        title: viewModel.isLastStep ? "生成我的计划" : "下一步",
                        systemImage: viewModel.isLastStep ? "sparkles" : "chevron.right",
                        isLoading: viewModel.isSaving,
                        isDisabled: !viewModel.canGoNext
                    ) {
                        if viewModel.isLastStep {
                            Task {
                                if await viewModel.complete() {
                                    onCompleted()
                                }
                            }
                        } else {
                            viewModel.next()
                        }
                    }
                }
            }
            .padding(FCSpacing.md)
            .navigationTitle("2 分钟生成计划")
            .task { viewModel.start() }
            .background(FCColor.pageBackground.ignoresSafeArea())
        }
    }
}

private struct GoalStep: View {
    @Binding var draft: UserProfileDraft

    var body: some View {
        StepContainer(title: "你的主要目标是什么？", subtitle: "先选一个最重要的目标，之后可以调整。") {
            OptionGrid(items: FitnessGoal.allCases, selection: $draft.goal) { $0.title }
        }
    }
}

private struct ExperienceStep: View {
    @Binding var draft: UserProfileDraft

    var body: some View {
        StepContainer(title: "你的训练经验？", subtitle: "这会影响动作难度和每次训练量。") {
            OptionGrid(items: ExperienceLevel.allCases, selection: $draft.experience) { $0.title }
        }
    }
}

private struct FrequencyStep: View {
    @Binding var draft: UserProfileDraft

    var body: some View {
        StepContainer(title: "每周和每次训练多久？", subtitle: "忙的时候也可以一键缩短。") {
            Stepper("每周 \(draft.weeklyFrequency) 次", value: $draft.weeklyFrequency, in: 1...6)
            Stepper("每次 \(draft.sessionMinutes) 分钟", value: $draft.sessionMinutes, in: 10...90, step: 5)
            Picker("性别", selection: $draft.gender) {
                ForEach(Gender.allCases) { gender in
                    Text(gender.title).tag(gender)
                }
            }
        }
    }
}

private struct EquipmentStep: View {
    let viewModel: OnboardingViewModel

    var body: some View {
        @Bindable var bindableViewModel = viewModel
        StepContainer(title: "你通常在哪里训练？", subtitle: "计划只会使用你能完成的动作。") {
            OptionGrid(items: TrainingLocation.allCases, selection: $bindableViewModel.draft.location) { $0.title }
            Text("可用器械")
                .font(.headline)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 92), spacing: 8)], spacing: 8) {
                ForEach([Equipment.bodyweight, .dumbbell, .barbell, .resistanceBand, .yogaMat, .machine, .kettlebell, .pullUpBar]) { item in
                    Button {
                        viewModel.toggleEquipment(item)
                    } label: {
                        Text(item.title)
                            .font(.footnote.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 42)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(viewModel.draft.equipment.contains(item) ? .white : FCColor.textPrimary)
                    .background(viewModel.draft.equipment.contains(item) ? FCColor.primary : FCColor.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
            }
        }
    }
}

private struct LimitationsStep: View {
    @Binding var draft: UserProfileDraft
    private let options = ["膝盖不适", "腰背不适", "肩部不适", "时间不固定"]

    var body: some View {
        StepContainer(title: "有什么需要避开的情况？", subtitle: "可跳过。涉及疼痛时，App 会更保守。") {
            ForEach(options, id: \.self) { option in
                Toggle(option, isOn: Binding(
                    get: { draft.limitations.contains(option) },
                    set: { enabled in
                        if enabled {
                            draft.limitations.append(option)
                        } else {
                            draft.limitations.removeAll { $0 == option }
                        }
                    }
                ))
            }
        }
    }
}

private struct StepContainer<Content: View>: View {
    let title: String
    let subtitle: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: FCSpacing.md) {
            Text(title)
                .font(.largeTitle.bold())
            Text(subtitle)
                .font(.body)
                .foregroundStyle(FCColor.textSecondary)
            content
        }
    }
}

private struct OptionGrid<Item: Identifiable & Equatable>: View {
    let items: [Item]
    @Binding var selection: Item?
    let title: (Item) -> String

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 132), spacing: 10)], spacing: 10) {
            ForEach(items) { item in
                Button {
                    selection = item
                } label: {
                    Text(title(item))
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 48)
                }
                .buttonStyle(.plain)
                .foregroundStyle(selection == item ? .white : FCColor.textPrimary)
                .background(selection == item ? FCColor.primary : FCColor.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
        }
    }
}
