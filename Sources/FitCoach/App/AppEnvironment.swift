import Foundation
import SwiftData

@MainActor
final class AppEnvironment {
    let modelContainer: ModelContainer
    let userProfileRepository: UserProfileRepositoryProtocol
    let exerciseRepository: ExerciseRepositoryProtocol
    let workoutPlanRepository: WorkoutPlanRepositoryProtocol
    let workoutSessionRepository: WorkoutSessionRepositoryProtocol
    let healthKitService: HealthKitServiceProtocol
    let planGenerationService: PlanGenerationServiceProtocol
    let aiService: AIServiceProtocol
    let subscriptionService: SubscriptionServiceProtocol
    let notificationService: NotificationServiceProtocol
    let analyticsService: AnalyticsServiceProtocol
    let shareService: ShareServiceProtocol
    let localDataResetService: LocalDataResetServiceProtocol

    init(
        modelContainer: ModelContainer,
        userProfileRepository: UserProfileRepositoryProtocol,
        exerciseRepository: ExerciseRepositoryProtocol,
        workoutPlanRepository: WorkoutPlanRepositoryProtocol,
        workoutSessionRepository: WorkoutSessionRepositoryProtocol,
        healthKitService: HealthKitServiceProtocol,
        planGenerationService: PlanGenerationServiceProtocol,
        aiService: AIServiceProtocol,
        subscriptionService: SubscriptionServiceProtocol,
        notificationService: NotificationServiceProtocol,
        analyticsService: AnalyticsServiceProtocol,
        shareService: ShareServiceProtocol,
        localDataResetService: LocalDataResetServiceProtocol
    ) {
        self.modelContainer = modelContainer
        self.userProfileRepository = userProfileRepository
        self.exerciseRepository = exerciseRepository
        self.workoutPlanRepository = workoutPlanRepository
        self.workoutSessionRepository = workoutSessionRepository
        self.healthKitService = healthKitService
        self.planGenerationService = planGenerationService
        self.aiService = aiService
        self.subscriptionService = subscriptionService
        self.notificationService = notificationService
        self.analyticsService = analyticsService
        self.shareService = shareService
        self.localDataResetService = localDataResetService
    }
}

extension AppEnvironment {
    static var live: AppEnvironment {
        make(isStoredInMemoryOnly: false, useMockExternalServices: false)
    }

    static var preview: AppEnvironment {
        make(isStoredInMemoryOnly: true, useMockExternalServices: true)
    }

    private static func make(isStoredInMemoryOnly: Bool, useMockExternalServices: Bool) -> AppEnvironment {
        do {
            let schema = Schema([
                UserProfileEntity.self,
                ExerciseEntity.self,
                WorkoutPlanEntity.self,
                WorkoutDayEntity.self,
                PlannedExerciseEntity.self,
                WorkoutSessionEntity.self,
                ExerciseLogEntity.self,
                SetLogEntity.self
            ])
            let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: isStoredInMemoryOnly)
            let container = try ModelContainer(for: schema, configurations: [configuration])
            let context = container.mainContext

            let userProfileRepository = SwiftDataUserProfileRepository(context: context)
            let exerciseRepository = SwiftDataExerciseRepository(context: context)
            let workoutPlanRepository = SwiftDataWorkoutPlanRepository(context: context)
            let workoutSessionRepository = SwiftDataWorkoutSessionRepository(context: context)
            let healthKitService: HealthKitServiceProtocol = useMockExternalServices ? MockHealthKitService() : HealthKitService()
            let aiService = AIService(client: MockAIClient(), safetyFilter: SafetyFilter())
            let analyticsService: AnalyticsServiceProtocol = useMockExternalServices ? MockAnalyticsService() : AnalyticsService()
            let subscriptionService: SubscriptionServiceProtocol = useMockExternalServices ? MockSubscriptionService() : StoreKitSubscriptionService()
            let notificationService: NotificationServiceProtocol = useMockExternalServices ? MockNotificationService() : NotificationService()
            let shareService = ShareService()
            let localDataResetService = SwiftDataResetService(context: context)
            let planGenerationService = PlanGenerationService(
                exerciseRepository: exerciseRepository,
                aiService: aiService,
                safetyPolicy: SafetyPolicy()
            )

            return AppEnvironment(
                modelContainer: container,
                userProfileRepository: userProfileRepository,
                exerciseRepository: exerciseRepository,
                workoutPlanRepository: workoutPlanRepository,
                workoutSessionRepository: workoutSessionRepository,
                healthKitService: healthKitService,
                planGenerationService: planGenerationService,
                aiService: aiService,
                subscriptionService: subscriptionService,
                notificationService: notificationService,
                analyticsService: analyticsService,
                shareService: shareService,
                localDataResetService: localDataResetService
            )
        } catch {
            fatalError("创建 SwiftData 容器失败：\(error.localizedDescription)")
        }
    }
}
