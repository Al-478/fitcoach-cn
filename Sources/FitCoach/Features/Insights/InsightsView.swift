import Charts
import SwiftUI

@MainActor
@Observable
final class InsightsViewModel {
    var summary: InsightSummary?
    var bodyMass: [BodyMassSample] = []
    var isLoading = false

    private let sessionRepository: WorkoutSessionRepositoryProtocol
    private let healthKitService: HealthKitServiceProtocol
    private let aggregator = InsightsAggregator()

    init(sessionRepository: WorkoutSessionRepositoryProtocol, healthKitService: HealthKitServiceProtocol) {
        self.sessionRepository = sessionRepository
        self.healthKitService = healthKitService
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        let sessions = (try? await sessionRepository.allSessions()) ?? []
        summary = aggregator.aggregate(sessions: sessions)
        bodyMass = (try? await healthKitService.fetchBodyMassHistory(days: 14)) ?? []
    }
}

struct InsightsView: View {
    @State var viewModel: InsightsViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: FCSpacing.md) {
                Text("训练数据")
                    .font(.largeTitle.bold())
                if let summary = viewModel.summary {
                    if summary.weekWorkoutCount == 0 {
                        EmptyStateView(title: "数据不够", message: "完成一次训练后会生成趋势。")
                    }
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 10)], spacing: 10) {
                        MetricTile(title: "本周训练", value: "\(summary.weekWorkoutCount)", unit: "次", hint: "目标每周 3 次", systemImage: "figure.strengthtraining.traditional")
                        MetricTile(title: "训练时长", value: "\(summary.weekDurationMinutes)", unit: "分钟", hint: "包含已完成训练", systemImage: "clock")
                        MetricTile(title: "总容量", value: String(format: "%.0f", summary.weekVolume), unit: "kg", hint: "重量 x 次数", systemImage: "scalemass")
                    }
                    TrendChart(title: "最近 8 周训练次数", points: summary.weeklyCounts, unit: "次")
                    TrendChart(title: "最近 8 周训练容量", points: summary.weeklyVolumes, unit: "kg")
                    Text(summary.explanation)
                        .font(.footnote)
                        .foregroundStyle(FCColor.textSecondary)
                        .fcCard()
                } else {
                    ProgressView("正在读取数据")
                }
            }
            .padding(FCSpacing.md)
        }
        .background(FCColor.pageBackground.ignoresSafeArea())
        .task { await viewModel.load() }
        .navigationTitle("数据")
    }
}

private struct TrendChart: View {
    let title: String
    let points: [WeeklyInsightPoint]
    let unit: String

    var body: some View {
        VStack(alignment: .leading, spacing: FCSpacing.sm) {
            Text(title)
                .font(.headline)
            Chart(points) { point in
                BarMark(
                    x: .value("周", point.weekStart, unit: .weekOfYear),
                    y: .value(unit, point.value)
                )
                .foregroundStyle(FCColor.primary)
            }
            .frame(height: 180)
            Text("图表只表达一个问题：\(title)。趋势需要持续记录后才更可靠。")
                .font(.caption)
                .foregroundStyle(FCColor.textSecondary)
        }
        .fcCard()
    }
}
