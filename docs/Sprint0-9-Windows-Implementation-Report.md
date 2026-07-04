# Sprint 0-9 Windows 第一轮实现报告

日期：2026-07-04

## 实现范围

本轮完成 Sprint 0 到 Sprint 9 在 Windows 阶段可完成的 MVP 代码骨架、Mock、种子数据、文档和测试代码。

当前未在 Xcode、iOS 模拟器、SwiftUI Preview、真机、HealthKit 或 StoreKit 沙盒中验证，必须在云 Mac 阶段继续检查。

## Sprint 覆盖

| Sprint | Windows 第一轮状态 |
| --- | --- |
| Sprint 0 项目初始化 | 已创建 XcodeGen 配置、App 入口、路由、环境注入、五 Tab、DesignSystem、服务协议与 Mock |
| Sprint 1 Onboarding | 已实现目标、经验、频率、时长、场景、器械、限制评估流程和 UserProfileRepository |
| Sprint 2 动作库 | 已创建 ExerciseEntity、Repository、80+ 中文动作种子数据、搜索筛选、详情、替代动作 |
| Sprint 3 计划和今日页 | 已实现 7 天规则计划生成、SafetyPolicy、TodayView 和 Mock HealthKit 摘要 |
| Sprint 4 训练执行 | 已实现组记录、休息计时、跳过原因、结束确认、训练总结、RPE 和容量计算 |
| Sprint 5 数据看板 | 已实现 Swift Charts 数据页、周训练摘要、8 周趋势和空状态 |
| Sprint 6 HealthKit | 已实现 HealthKitServiceProtocol、Mock 和真实实现草案，含读取摘要与写入 workout |
| Sprint 7 AI 教练 | 已实现 AIClientProtocol、MockAIClient、AIService、SafetyFilter、LocalAdviceTemplate |
| Sprint 8 StoreKit | 已实现 SubscriptionServiceProtocol、Mock、StoreKit 2 草案、订阅页、本地 StoreKit 配置 |
| Sprint 9 通知/分享/隐私 | 已实现通知服务草案、分享文本脱敏、设置页、隐私政策、用户协议、健康免责声明、删除本地数据 |

## 主要文件

- `project.yml`
- `Resources/Info.plist`
- `Resources/FitCoach.storekit`
- `Resources/PrivacyPolicy.md`
- `Resources/TermsOfService.md`
- `Resources/HealthDisclaimer.md`
- `Sources/FitCoach/App/*`
- `Sources/FitCoach/Domain/Models/DomainModels.swift`
- `Sources/FitCoach/Data/SwiftDataModels/Entities.swift`
- `Sources/FitCoach/Data/Repositories/Repositories.swift`
- `Sources/FitCoach/Data/SeedData/ExerciseSeedData.swift`
- `Sources/FitCoach/Services/*`
- `Sources/FitCoach/Features/*`
- `Tests/UnitTests/*`
- `Tests/UITests/FitCoachUITests.swift`
- `docs/MacVerificationChecklist.md`

## Windows 阶段完成情况

1. 已创建 SwiftUI + MVVM + SwiftData + Service + Repository 目录结构。
2. 已使用 D 版“AI 私教工作台”作为今日页体验方向。
3. 已创建 HealthKit、AI、StoreKit、通知、Analytics 的协议和 Mock。
4. 已创建真实 HealthKit、StoreKit 2、UserNotifications 实现草案。
5. 已创建 80+ 中文动作种子数据。
6. 已创建 Repository、规则计划生成、训练记录、数据聚合、AI、订阅测试代码。
7. 已创建 UI 测试草案。
8. 已更新 README 和 docs 索引，改为 XcodeGen 工程策略。

## Mac 必检项

1. `xcodegen generate` 是否能生成工程。
2. Xcode 是否能编译 `FitCoach`、`FitCoachTests`、`FitCoachUITests`。
3. SwiftData `@Model` 中数组字段、关系和初始化器是否需要针对当前 Xcode 调整。
4. SwiftUI Observation 的 `@Observable`、`@Bindable`、`@State` 组合是否在目标 Xcode 版本通过。
5. HealthKit capability、Info.plist 权限文案、真机授权、读取和写入 workout。
6. StoreKit 本地配置、沙盒购买、恢复购买、订阅过期状态。
7. UserNotifications 真机授权和提醒触发。
8. iPhone SE、大屏 iPhone、深色模式、动态字体布局。
9. UI 测试选择器需要根据真实可访问性树补强。

## 可能编译风险

1. Windows 无 Swift 编译器，当前只能做静态文件检查。
2. SwiftData 对 `[String]`、`[UUID]` 这类数组属性的持久化行为需用 Xcode 实测。
3. HealthKit 草案已改为 `quantityType(forIdentifier:)` 的保守写法，但仍需真机验证权限与数据返回。
4. StoreKit `.storekit` JSON 结构需要 Xcode 打开确认。
5. XcodeGen 已排除 `Info.plist` 作为普通资源复制，但仍需检查 Markdown 和 StoreKit 文件是否进入 bundle。
6. UI 测试目前是草案，尚未绑定真实按钮 accessibility 标识。

## Mac 编译前修复记录

2026-07-04 已完成一轮编译前风险修复：

1. `FitCoachApp` 改用 `AppEnvironment.live`，正式 App 使用持久化 SwiftData 容器。
2. `AppEnvironment` 拆分 live / preview，外部能力可在真实草案和 Mock 间切换。
3. 动作种子数据从静态 `ExerciseEntity` 改为值类型 definition + factory，避免 SwiftData 跨上下文复用模型对象。
4. 训练执行页按动作保存组记录和跳过原因，切换动作不再丢失已完成组。
5. HealthKit 类型构造改为 `HKObjectType.quantityType(forIdentifier:)`。
6. `project.yml` 排除 `Info.plist` 普通资源复制。
7. 今日页导航改为 `navigationDestination(isPresented:)`，避免 `WorkoutDayEntity` Hashable 约束风险。

## 云 Mac 建议命令

```bash
brew install xcodegen
xcodegen generate
xcodebuild -scheme FitCoach -destination 'platform=iOS Simulator,name=iPhone 15' build
xcodebuild -scheme FitCoachTests -destination 'platform=iOS Simulator,name=iPhone 15' test
xcodebuild -scheme FitCoachUITests -destination 'platform=iOS Simulator,name=iPhone 15' test
```

## 是否建议进入 Sprint 10

建议先不要直接进入完整 Sprint 10。

推荐先执行“云 Mac 编译修复小 Sprint”：

1. 生成 Xcode 工程。
2. 修复编译错误。
3. 跑通单元测试。
4. 在模拟器走通 Onboarding -> 今日页 -> 开始训练 -> 总结。
5. 再进入 Sprint 10 的适配、无障碍、性能和 TestFlight 准备。
