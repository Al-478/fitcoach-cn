import SwiftUI

struct MainTabView: View {
    let environment: AppEnvironment

    var body: some View {
        TabView {
            NavigationStack {
                TodayView(viewModel: TodayViewModel(
                    profileRepository: environment.userProfileRepository,
                    planRepository: environment.workoutPlanRepository,
                    planGenerationService: environment.planGenerationService,
                    healthKitService: environment.healthKitService,
                    aiService: environment.aiService,
                    sessionRepository: environment.workoutSessionRepository,
                    analyticsService: environment.analyticsService
                ))
            }
            .tabItem { Label("今日", systemImage: "figure.strengthtraining.traditional") }

            NavigationStack {
                PlanView(viewModel: PlanViewModel(
                    planRepository: environment.workoutPlanRepository,
                    profileRepository: environment.userProfileRepository,
                    planGenerationService: environment.planGenerationService
                ))
            }
            .tabItem { Label("计划", systemImage: "calendar") }

            NavigationStack {
                ExerciseLibraryView(viewModel: ExerciseLibraryViewModel(repository: environment.exerciseRepository))
            }
            .tabItem { Label("训练", systemImage: "list.bullet.rectangle") }

            NavigationStack {
                InsightsView(viewModel: InsightsViewModel(
                    sessionRepository: environment.workoutSessionRepository,
                    healthKitService: environment.healthKitService
                ))
            }
            .tabItem { Label("数据", systemImage: "chart.xyaxis.line") }

            NavigationStack {
                ProfileView(viewModel: ProfileViewModel(
                    profileRepository: environment.userProfileRepository,
                    subscriptionService: environment.subscriptionService,
                    healthKitService: environment.healthKitService,
                    notificationService: environment.notificationService,
                    localDataResetService: environment.localDataResetService
                ))
            }
            .tabItem { Label("我的", systemImage: "person.crop.circle") }
        }
        .tint(FCColor.primary)
    }
}
