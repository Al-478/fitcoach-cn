import SwiftUI

@MainActor
@Observable
final class ExerciseLibraryViewModel {
    var query = ""
    var selectedMuscle: MuscleGroup?
    var selectedEquipment: Equipment?
    var selectedDifficulty: ExerciseDifficulty?
    var exercises: [ExerciseEntity] = []
    var isLoading = false
    var errorMessage: String?

    let repository: ExerciseRepositoryProtocol

    init(repository: ExerciseRepositoryProtocol) {
        self.repository = repository
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            try await repository.seedIfNeeded()
            exercises = try await repository.search(query: query, muscle: selectedMuscle, equipment: selectedEquipment, difficulty: selectedDifficulty)
        } catch {
            errorMessage = "动作库加载失败。"
        }
    }

    func resetFilters() {
        selectedMuscle = nil
        selectedEquipment = nil
        selectedDifficulty = nil
    }
}

struct ExerciseLibraryView: View {
    @State var viewModel: ExerciseLibraryViewModel

    var body: some View {
        @Bindable var bindableViewModel = viewModel
        VStack(spacing: 0) {
            filterBar
            List(viewModel.exercises) { exercise in
                NavigationLink {
                    ExerciseDetailView(exercise: exercise, viewModel: ExerciseDetailViewModel(repository: viewModel.repository, exercise: exercise))
                } label: {
                    ExerciseRowView(exercise: exercise)
                }
            }
            .listStyle(.plain)
            .overlay {
                if viewModel.exercises.isEmpty && !viewModel.isLoading {
                    EmptyStateView(title: "没有动作", message: "换一个筛选条件试试。")
                        .padding()
                }
            }
        }
        .searchable(text: $bindableViewModel.query, prompt: "搜索动作、肌群或器械")
        .onChange(of: viewModel.query) { _, _ in Task { await viewModel.load() } }
        .task { await viewModel.load() }
        .navigationTitle("动作库")
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: FCSpacing.xs) {
                Menu(viewModel.selectedMuscle?.title ?? "肌群") {
                    Button("全部") { viewModel.selectedMuscle = nil; Task { await viewModel.load() } }
                    ForEach(MuscleGroup.allCases) { item in
                        Button(item.title) { viewModel.selectedMuscle = item; Task { await viewModel.load() } }
                    }
                }
                Menu(viewModel.selectedEquipment?.title ?? "器械") {
                    Button("全部") { viewModel.selectedEquipment = nil; Task { await viewModel.load() } }
                    ForEach(Equipment.allCases) { item in
                        Button(item.title) { viewModel.selectedEquipment = item; Task { await viewModel.load() } }
                    }
                }
                Menu(viewModel.selectedDifficulty?.title ?? "难度") {
                    Button("全部") { viewModel.selectedDifficulty = nil; Task { await viewModel.load() } }
                    ForEach(ExerciseDifficulty.allCases) { item in
                        Button(item.title) { viewModel.selectedDifficulty = item; Task { await viewModel.load() } }
                    }
                }
                Button("重置") {
                    viewModel.resetFilters()
                    Task { await viewModel.load() }
                }
            }
            .padding(.horizontal, FCSpacing.md)
            .padding(.vertical, FCSpacing.sm)
        }
        .background(FCColor.pageBackground)
    }
}

struct ExerciseRowView: View {
    let exercise: ExerciseEntity

    var body: some View {
        VStack(alignment: .leading, spacing: FCSpacing.xs) {
            Text(exercise.name)
                .font(.headline)
            Text(exercise.muscleGroups.map(\.title).joined(separator: "、") + " · " + exercise.equipment.map(\.title).joined(separator: "、"))
                .font(.caption)
                .foregroundStyle(FCColor.textSecondary)
            Text(exercise.difficulty.title)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(FCColor.primary)
        }
        .padding(.vertical, 4)
    }
}

@MainActor
@Observable
final class ExerciseDetailViewModel {
    var alternatives: [ExerciseEntity] = []
    private let repository: ExerciseRepositoryProtocol
    private let exercise: ExerciseEntity

    init(repository: ExerciseRepositoryProtocol, exercise: ExerciseEntity) {
        self.repository = repository
        self.exercise = exercise
    }

    func loadAlternatives() async {
        alternatives = (try? await repository.alternatives(for: exercise, availableEquipment: exercise.equipment)) ?? []
    }
}

struct ExerciseDetailView: View {
    let exercise: ExerciseEntity
    @State var viewModel: ExerciseDetailViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: FCSpacing.md) {
                Text(exercise.name)
                    .font(.largeTitle.bold())
                FlowTags(items: exercise.muscleGroups.map(\.title) + exercise.equipment.map(\.title) + [exercise.difficulty.title])
                SectionBlock(title: "动作步骤", items: exercise.instructions)
                SectionBlock(title: "常见错误", items: exercise.commonMistakes)
                if !exercise.contraindications.isEmpty {
                    SectionBlock(title: "谨慎选择", items: exercise.contraindications)
                }
                Text("替代动作")
                    .font(.headline)
                ForEach(viewModel.alternatives) { item in
                    ExerciseRowView(exercise: item)
                        .fcCard()
                }
                PrimaryButton(title: "加入训练", systemImage: "plus") {}
            }
            .padding(FCSpacing.md)
        }
        .background(FCColor.pageBackground.ignoresSafeArea())
        .task { await viewModel.loadAlternatives() }
    }
}

private struct SectionBlock: View {
    let title: String
    let items: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: FCSpacing.sm) {
            Text(title)
                .font(.headline)
            ForEach(items, id: \.self) { item in
                HStack(alignment: .top) {
                    Image(systemName: "checkmark.circle")
                        .foregroundStyle(FCColor.primary)
                    Text(item)
                        .font(.subheadline)
                }
            }
        }
        .fcCard()
    }
}

@MainActor
final class InMemoryExerciseRepository: ExerciseRepositoryProtocol {
    var items: [ExerciseEntity] = ExerciseSeedData.makeEntities()

    func seedIfNeeded() async throws {}
    func allExercises() async throws -> [ExerciseEntity] { items }
    func search(query: String, muscle: MuscleGroup?, equipment: Equipment?, difficulty: ExerciseDifficulty?) async throws -> [ExerciseEntity] {
        items.filter { exercise in
            (query.isEmpty || exercise.name.contains(query))
            && (muscle == nil || exercise.muscleGroups.contains(muscle!))
            && (equipment == nil || exercise.equipment.contains(equipment!))
            && (difficulty == nil || exercise.difficulty == difficulty)
        }
    }
    func alternatives(for exercise: ExerciseEntity, availableEquipment: [Equipment]) async throws -> [ExerciseEntity] {
        items.filter { $0.id != exercise.id && !$0.muscleGroups.isEmpty }.prefix(5).map { $0 }
    }
}
