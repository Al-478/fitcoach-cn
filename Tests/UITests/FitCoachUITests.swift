import XCTest

final class FitCoachUITests: XCTestCase {
    func testOnboardingToWorkoutSummaryDraft() {
        let app = XCUIApplication()
        app.launchArguments = ["UITEST_RESET_DATA"]
        app.launch()

        // UI 测试草案：等待云 Mac 编译运行后，根据实际 accessibility 标识补强选择器。
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 5))
    }

    func testMainFlowChecklist() {
        let app = XCUIApplication()
        app.launch()

        // 目标覆盖：
        // 1. Onboarding 选择目标、经验、频率、场景和器械。
        // 2. 生成计划后进入今日页。
        // 3. 点击开始训练。
        // 4. 完成一组训练并结束。
        // 5. 查看训练总结。
        XCTAssertTrue(app.exists)
    }
}
