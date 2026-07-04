import SwiftUI

@MainActor
@Observable
final class ProfileViewModel {
    var profile: UserProfileEntity?
    var entitlement: ProEntitlement = .free
    var healthStatus: HealthAuthorizationStatus = .notDetermined
    var reminderEnabled = false
    var showDeleteConfirmation = false
    var message: String?

    private let profileRepository: UserProfileRepositoryProtocol
    let subscriptionService: SubscriptionServiceProtocol
    private let healthKitService: HealthKitServiceProtocol
    private let notificationService: NotificationServiceProtocol
    private let localDataResetService: LocalDataResetServiceProtocol

    init(
        profileRepository: UserProfileRepositoryProtocol,
        subscriptionService: SubscriptionServiceProtocol,
        healthKitService: HealthKitServiceProtocol,
        notificationService: NotificationServiceProtocol,
        localDataResetService: LocalDataResetServiceProtocol
    ) {
        self.profileRepository = profileRepository
        self.subscriptionService = subscriptionService
        self.healthKitService = healthKitService
        self.notificationService = notificationService
        self.localDataResetService = localDataResetService
    }

    func load() async {
        profile = try? await profileRepository.currentProfile()
        entitlement = await subscriptionService.currentEntitlement()
    }

    func requestHealthKit() async {
        do {
            healthStatus = try await healthKitService.requestAuthorization()
        } catch {
            healthStatus = .denied
        }
    }

    func toggleReminder(_ enabled: Bool) async {
        do {
            if enabled {
                let authorized = try await notificationService.requestAuthorization()
                if authorized {
                    try await notificationService.scheduleTrainingReminder(weekday: 2, hour: 19, minute: 30)
                }
                reminderEnabled = authorized
            } else {
                await notificationService.cancelTrainingReminders()
                reminderEnabled = false
            }
        } catch {
            message = "提醒设置失败。"
        }
    }

    func deleteLocalData() async {
        do {
            try await localDataResetService.deleteAllLocalData()
            message = "本地数据已删除。"
        } catch {
            message = "删除失败，请稍后重试。"
        }
    }
}

struct ProfileView: View {
    @State var viewModel: ProfileViewModel

    var body: some View {
        @Bindable var bindableViewModel = viewModel
        List {
            Section {
                HStack {
                    Text("林")
                        .font(.title.bold())
                        .foregroundStyle(.white)
                        .frame(width: 54, height: 54)
                        .background(FCColor.primary)
                        .clipShape(Circle())
                    VStack(alignment: .leading) {
                        Text("林同学")
                            .font(.headline)
                        Text(viewModel.profile.map { "\($0.experience.title) · \($0.goal.title) · 每周 \($0.weeklyFrequency) 次" } ?? "未完成评估")
                            .font(.caption)
                            .foregroundStyle(FCColor.textSecondary)
                    }
                }
            }

            Section("Pro") {
                NavigationLink {
                    SubscriptionView(viewModel: SubscriptionViewModel(service: viewModel.subscriptionService))
                } label: {
                    SettingsRow(title: "FitCoach Pro", subtitle: viewModel.entitlement.isPro ? "已解锁 Pro 权益" : "AI 周计划、深度复盘和趋势分析", systemImage: "sparkles")
                }
            }

            Section("权限与提醒") {
                Button {
                    Task { await viewModel.requestHealthKit() }
                } label: {
                    SettingsRow(title: "HealthKit 权限", subtitle: "读取步数、活动能量、心率和体重", systemImage: "heart")
                }
                Toggle("训练提醒", isOn: Binding(
                    get: { viewModel.reminderEnabled },
                    set: { enabled in Task { await viewModel.toggleReminder(enabled) } }
                ))
            }

            Section("合规与设置") {
                NavigationLink("隐私政策") { MarkdownLegalView(title: "隐私政策", fileName: "PrivacyPolicy") }
                NavigationLink("用户协议") { MarkdownLegalView(title: "用户协议", fileName: "TermsOfService") }
                NavigationLink("健康免责声明") { MarkdownLegalView(title: "健康免责声明", fileName: "HealthDisclaimer") }
                Button(role: .destructive) {
                    viewModel.showDeleteConfirmation = true
                } label: {
                    Text("删除本地数据")
                }
            }
        }
        .navigationTitle("我的")
        .task { await viewModel.load() }
        .confirmationDialog("确认删除本地数据？", isPresented: $bindableViewModel.showDeleteConfirmation) {
            Button("删除本地评估、计划和训练记录", role: .destructive) {
                Task { await viewModel.deleteLocalData() }
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("此操作不会删除 Apple 健康中的系统数据。")
        }
    }
}

private struct SettingsRow: View {
    let title: String
    let subtitle: String
    let systemImage: String

    var body: some View {
        HStack {
            Image(systemName: systemImage)
                .foregroundStyle(FCColor.primary)
            VStack(alignment: .leading) {
                Text(title)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(FCColor.textSecondary)
            }
        }
    }
}

struct MarkdownLegalView: View {
    let title: String
    let fileName: String

    var body: some View {
        ScrollView {
            Text(loadText())
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(FCSpacing.md)
        }
        .navigationTitle(title)
    }

    private func loadText() -> String {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "md"),
              let text = try? String(contentsOf: url) else {
            return "文档暂不可用，请稍后再试。"
        }
        return text
    }
}
