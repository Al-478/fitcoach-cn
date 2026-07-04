import SwiftData
import SwiftUI

@main
@MainActor
struct FitCoachApp: App {
    private let environment = AppEnvironment.live

    var body: some Scene {
        WindowGroup {
            AppRouterView(environment: environment)
                .modelContainer(environment.modelContainer)
        }
    }
}
