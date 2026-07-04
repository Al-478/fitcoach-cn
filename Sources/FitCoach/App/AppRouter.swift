import SwiftUI

enum AppRoute {
    case loading
    case onboarding
    case main
}

@MainActor
@Observable
final class AppRouterViewModel {
    var route: AppRoute = .loading
    private let userProfileRepository: UserProfileRepositoryProtocol
    private let exerciseRepository: ExerciseRepositoryProtocol
    private let analyticsService: AnalyticsServiceProtocol

    init(
        userProfileRepository: UserProfileRepositoryProtocol,
        exerciseRepository: ExerciseRepositoryProtocol,
        analyticsService: AnalyticsServiceProtocol
    ) {
        self.userProfileRepository = userProfileRepository
        self.exerciseRepository = exerciseRepository
        self.analyticsService = analyticsService
    }

    func bootstrap() async {
        do {
            try await exerciseRepository.seedIfNeeded()
            let profile = try await userProfileRepository.currentProfile()
            route = profile == nil ? .onboarding : .main
        } catch {
            route = .onboarding
        }
    }

    func completeOnboarding() {
        analyticsService.track(.onboardingCompleted)
        route = .main
    }
}

struct AppRouterView: View {
    let environment: AppEnvironment
    @State private var viewModel: AppRouterViewModel

    init(environment: AppEnvironment) {
        self.environment = environment
        _viewModel = State(initialValue: AppRouterViewModel(
            userProfileRepository: environment.userProfileRepository,
            exerciseRepository: environment.exerciseRepository,
            analyticsService: environment.analyticsService
        ))
    }

    var body: some View {
        Group {
            switch viewModel.route {
            case .loading:
                ProgressView("正在准备你的训练计划")
            case .onboarding:
                OnboardingFlow(
                    viewModel: OnboardingViewModel(
                        repository: environment.userProfileRepository,
                        analyticsService: environment.analyticsService
                    ),
                    onCompleted: viewModel.completeOnboarding
                )
            case .main:
                MainTabView(environment: environment)
            }
        }
        .task {
            await viewModel.bootstrap()
        }
    }
}
