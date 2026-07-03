# Codex 开发计划

版本：v1.1  
日期：2026-07-03  
目标：让 Codex 按 Sprint 推进 FitCoach CN 从空项目到可提交 App Store 的 iOS App

## 1. 开发方式

建议采用“文档驱动 + 小步提交 + 每 Sprint 可运行”的方式。

每次给 Codex 的任务都应包含：

1. 目标。
2. 涉及文件。
3. 验收标准。
4. 不要做的范围。
5. 测试要求。

原则：

1. 每个 Sprint 结束必须能运行 App。
2. 每次改动尽量有预览或测试。
3. 先实现本地闭环，再接入 AI、HealthKit 和订阅。
4. AI 和 HealthKit 都要有 Mock，避免开发被外部依赖卡住。

## 2. Sprint 总览

| Sprint | 周期 | 目标 |
| --- | --- | --- |
| Sprint -1 | 1 到 2 天 | Windows 与云 Mac 协作环境准备 |
| Sprint 0 | 2 到 3 天 | 创建 Xcode 项目、基础架构、代码规范 |
| Sprint 1 | 1 周 | Onboarding 和用户资料 |
| Sprint 2 | 1 周 | 动作库和本地种子数据 |
| Sprint 3 | 1 周 | 规则计划生成和今日页 |
| Sprint 4 | 1 周 | 训练执行和训练总结 |
| Sprint 5 | 1 周 | 数据看板和 Swift Charts |
| Sprint 6 | 1 周 | HealthKit 接入 |
| Sprint 7 | 1 周 | AI 教练和降级策略 |
| Sprint 8 | 1 周 | StoreKit 订阅和权限墙 |
| Sprint 9 | 1 周 | 通知、分享、隐私和设置 |
| Sprint 10 | 1 到 2 周 | 测试、性能、无障碍、TestFlight |
| Sprint 11 | 1 周 | App Store 上线材料和审核修复 |

## 2.1 Windows + 云 Mac 协作原则

当前默认开发方式：

1. Windows 负责需求、文档、代码生成、代码审查、数据文件、Prompt 和测试用例设计。
2. 云 Mac 负责 Xcode 工程创建、编译、模拟器、真机、签名、TestFlight 和 App Store。
3. 每个 Sprint 的验收都拆成“Windows 可检查项”和“Mac 必检项”。
4. Codex 在 Windows 上不能把“代码已写好”等同于“App 已编译通过”。
5. 所有涉及 HealthKit、StoreKit、通知、签名、Capabilities 的功能，必须在 Mac 上二次验证。

Windows 可检查项：

1. 文件是否创建完整。
2. 架构是否符合文档。
3. Swift 代码是否明显缺少类型、协议或依赖。
4. Mock、种子数据、Prompt、隐私文案是否完整。
5. 单元测试和 UI 测试代码是否已编写。

Mac 必检项：

1. Xcode 编译。
2. SwiftUI Preview 或模拟器渲染。
3. 真机权限和系统能力。
4. StoreKit 沙盒交易。
5. Archive 和 TestFlight。

## 2.2 Sprint -1：协作环境准备

目标：

1. 明确 Windows 与云 Mac 的职责分工。
2. 准备 Git 仓库和云 Mac 构建环境。
3. 确保后续 Sprint 不因本地无法编译 iOS 而卡住。

Windows 任务：

1. 初始化 Git 仓库或确认已有远程仓库。
2. 保存并维护 5 份核心文档。
3. 准备 `README.md`，说明项目目标和开发方式。
4. 准备 `docs` 或根目录文档索引。
5. 准备动作库和种子数据格式草案。

云 Mac 任务：

1. 安装最新稳定版 Xcode。
2. 登录 Apple Developer 账号。
3. 创建或确认 Bundle ID。
4. 创建 Xcode SwiftUI 项目。
5. 配置 Git 拉取 Windows 侧代码。
6. 确认能运行空 App。

验收标准：

Windows 可检查项：

1. 文档齐全。
2. Git 仓库可提交。
3. 后续 Prompt 明确区分 Windows 和 Mac 验收。

Mac 必检项：

1. Xcode 能打开项目。
2. 空 App 能在模拟器运行。
3. Git 能正常同步代码。

Codex Prompt：

```text
请执行 Sprint -1：Windows 与云 Mac 协作环境准备。
背景：
我在 Windows 上使用 Codex 开发 iOS App，最终会在云 Mac 上用 Xcode 编译、测试、签名和上线。

要求：
1. 检查当前项目文档是否齐全。
2. 创建或更新 README.md，说明项目目标、技术栈、Windows 阶段能做什么、云 Mac 阶段必须做什么。
3. 创建 docs 索引或在 README 中链接核心文档。
4. 不创建需要 Xcode 才能验证的大量工程配置，除非我明确提供云 Mac 环境。
5. 输出云 Mac 初始化清单，包括 Xcode、Apple Developer、Bundle ID、Capabilities、TestFlight。

验收：
1. Windows 上文档和仓库结构清晰。
2. 后续 Sprint 可以直接按文档推进。
3. 明确列出哪些事项必须到 Mac 上验证。
```

## 3. Sprint 0：项目初始化

目标：

1. 创建 iOS SwiftUI 项目。
2. 设置最低 iOS 17。
3. 建立目录结构。
4. 添加 SwiftData ModelContainer。
5. 添加 DesignSystem 基础组件。

任务：

1. 创建 `FitCoach.xcodeproj`。
2. 创建 `AppEnvironment`，集中注入 Service。
3. 创建 `MainTabView` 和 5 个空 Tab。
4. 创建颜色、间距、按钮、卡片组件。
5. 添加 Logger。

验收标准：

Windows 可检查项：

1. SwiftUI 项目骨架文件已生成或已准备好迁移到 Xcode。
2. App、Features、Domain、Data、Services、DesignSystem 目录结构清晰。
3. MainTabView、Mock Service、DesignSystem 基础组件代码已编写。

Mac 必检项：

1. App 能在模拟器启动。
2. 底部 5 个 Tab 可切换。
3. 无编译警告。
4. 至少有 1 个 SwiftUI Preview 可运行。

Codex Prompt：

```text
请基于《技术架构文档.md》和《UI/UX 设计规范.md》创建 iOS SwiftUI 项目骨架。
要求：
1. 最低支持 iOS 17。
2. 使用 SwiftUI、SwiftData、MVVM。
3. 建立 App、Features、Domain、Data、Services、DesignSystem 目录。
4. 实现 MainTabView，包含 今日、计划、训练、数据、我的 5 个 Tab。
5. 添加基础 DesignSystem：颜色、间距、PrimaryButton、MetricTile、WorkoutCard 占位组件。
6. 不接入真实 HealthKit、AI、StoreKit，只创建协议和 Mock。
验收：
1. 项目可编译运行。
2. iPhone SE 和大屏 iPhone 预览不截断。
3. 提供本次变更摘要和测试结果。
```

## 4. Sprint 1：Onboarding 和用户资料

目标：

完成新用户评估流程，并保存 UserProfile。

任务：

1. 实现 OnboardingFlow。
2. 创建 UserProfileEntity。
3. 创建 UserProfileRepository。
4. 完成必填校验。
5. 完成首次启动路由判断。

验收标准：

1. 新用户首次启动进入评估。
2. 完成评估后进入今日页。
3. 关闭重启后不再重复评估。
4. 非必填字段可跳过。

Codex Prompt：

```text
请实现 Sprint 1：Onboarding 和用户资料。
参考《PRD 产品需求文档.md》的 4.1 新手评估，以及《技术架构文档.md》的 UserProfile 模型。
要求：
1. 使用 SwiftData 保存 UserProfileEntity。
2. Onboarding 至少包含目标、经验、频率、时长、训练场景、器械、限制 7 个步骤。
3. 必填字段未完成时禁用下一步或完成按钮。
4. 完成后进入 MainTabView 的今日页。
5. 写 UserProfileRepository 的单元测试。
不要做：
1. 不实现真实计划生成。
2. 不接入 HealthKit。
验收：
1. App 可运行。
2. 首次启动和二次启动路由正确。
3. 单元测试通过。
```

## 5. Sprint 2：动作库和种子数据

目标：

建立可被计划生成使用的动作库。

任务：

1. 创建 ExerciseEntity。
2. 创建 ExerciseRepository。
3. 添加 80 个动作种子数据。
4. 实现动作库列表、搜索、筛选、详情。
5. 支持替代动作查询。

验收标准：

1. 动作库至少 80 个动作。
2. 可按肌群、器械、难度筛选。
3. 动作详情包含说明、常见错误、替代动作。

Codex Prompt：

```text
请实现 Sprint 2：动作库和种子数据。
参考《PRD 产品需求文档.md》的 4.5 动作库，以及《UI/UX 设计规范.md》的 ExerciseLibraryView。
要求：
1. 使用 SwiftData 保存 ExerciseEntity。
2. App 首次启动时导入 80 个中文动作种子数据。
3. 实现 ExerciseLibraryView、ExerciseDetailView。
4. 支持搜索、肌群筛选、器械筛选、难度筛选。
5. 替代动作必须匹配相近肌群和可用器械。
测试：
1. Repository 单元测试。
2. 种子数据数量测试。
3. 筛选逻辑测试。
```

## 6. Sprint 3：计划生成和今日页

目标：

实现本地规则计划生成，今日页展示训练。

任务：

1. 创建 WorkoutPlanEntity、WorkoutDayEntity、PlannedExerciseEntity。
2. 实现 PlanConstraintBuilder。
3. 实现 WorkoutTemplateSelector。
4. 实现 ExerciseMatcher。
5. 实现 SafetyPolicy。
6. 实现 TodayView。

验收标准：

1. 完成评估后生成 7 天计划。
2. 今日页展示当天训练。
3. 无器械用户计划不出现器械动作。
4. 有限制条件时避开高风险动作。

Codex Prompt：

```text
请实现 Sprint 3：规则计划生成和今日页。
参考《技术架构文档.md》的计划生成架构和《PRD 产品需求文档.md》的 4.2、4.3。
要求：
1. 不调用 AI，先实现本地规则生成。
2. 根据用户目标、经验、频率、时长、场景、器械生成 7 天计划。
3. 新手每天主训练不超过 6 个动作。
4. HealthKit 摘要先使用 MockHealthKitService。
5. 今日页首屏必须有开始训练按钮。
测试：
1. 计划生成单元测试。
2. SafetyPolicy 单元测试。
3. TodayViewModel 测试。
```

## 7. Sprint 4：训练执行和训练总结

目标：

让用户能完成一次训练并保存记录。

任务：

1. 创建 WorkoutSessionEntity、ExerciseLogEntity、SetLogEntity。
2. 实现 WorkoutPlayerView。
3. 实现组记录、休息计时、跳过动作、结束确认。
4. 实现 WorkoutSummaryView。
5. 计算训练容量。

验收标准：

1. 用户可以从今日页开始训练。
2. 可以记录重量、次数和完成状态。
3. 完成后生成总结并保存。
4. 重启 App 后仍可查看训练记录。

Codex Prompt：

```text
请实现 Sprint 4：训练执行和训练总结。
参考《PRD 产品需求文档.md》的 4.4、4.6，以及《UI/UX 设计规范.md》的 WorkoutPlayerView。
要求：
1. 训练执行页隐藏 Tab Bar。
2. 每组支持重量、次数、完成状态。
3. 完成一组后启动休息计时器。
4. 支持跳过动作并记录原因。
5. 训练完成后保存 WorkoutSessionEntity，并进入总结页。
6. 计算总训练容量：重量 x 次数，徒手动作可按 0 或 bodyweightFactor 记录。
测试：
1. WorkoutSession 保存测试。
2. 训练容量计算测试。
3. WorkoutPlayerViewModel 测试。
```

## 8. Sprint 5：数据看板

目标：

用 Swift Charts 展示训练趋势。

任务：

1. 本周训练摘要。
2. 周训练次数趋势。
3. 训练容量趋势。
4. 体重趋势占位。
5. 空状态处理。

验收标准：

1. 有训练记录时展示趋势。
2. 无数据时展示空状态。
3. 图表有文字解释。

Codex Prompt：

```text
请实现 Sprint 5：数据看板。
参考《UI/UX 设计规范.md》的 InsightsView。
要求：
1. 使用 Swift Charts。
2. 展示本周训练次数、训练时长、总容量。
3. 展示最近 8 周训练次数趋势和容量趋势。
4. 数据不足时显示 EmptyState。
5. 图表必须有文字摘要，不能只有图。
测试：
1. InsightsViewModel 单元测试。
2. 空状态测试。
3. 趋势聚合逻辑测试。
```

## 9. Sprint 6：HealthKit 接入

目标：

读取健康摘要并写入训练记录。

任务：

1. 添加 HealthKit capability。
2. 实现 HealthKitService。
3. 请求读取和写入权限。
4. 今日页展示步数、活动能量、心率或体重。
5. 训练完成后写入 workout。

验收标准：

1. 权限文案清楚说明用途。
2. 拒绝权限后训练功能可用。
3. 已授权时今日页展示真实数据。
4. 训练完成后写入 Apple Health。

Codex Prompt：

```text
请实现 Sprint 6：HealthKit 接入。
参考《技术架构文档.md》的 HealthKit 架构和《PRD 产品需求文档.md》的 4.7。
要求：
1. 添加 HealthKitServiceProtocol 的真实实现。
2. 请求读取 stepCount、activeEnergyBurned、heartRate、bodyMass 权限。
3. 请求写入 workout 权限。
4. 权限拒绝后使用空摘要，不阻塞训练。
5. 训练完成后尝试写入 HKWorkout。
6. 不上传 HealthKit 原始数据。
测试：
1. 使用 MockHealthKitService 覆盖 ViewModel。
2. 真机能力用手动测试清单验证。
```

## 10. Sprint 7：AI 教练

目标：

接入可替换 AIClient，并实现复盘、解释、替换建议。

任务：

1. 定义 AIClientProtocol。
2. 实现 MockAIClient。
3. 实现 RemoteAIClient 或 BackendAIClient。
4. 实现 SafetyFilter。
5. 在今日页、训练总结、动作替换中使用 AI 文案。

验收标准：

1. AI 失败时使用本地模板。
2. 不发送 HealthKit 原始数据。
3. 疼痛和伤病输入触发安全提示。
4. AI 生成内容不会阻塞训练流程。

Codex Prompt：

```text
请实现 Sprint 7：AI 教练。
参考《技术架构文档.md》的 AI 架构和《PRD 产品需求文档.md》的 4.8。
要求：
1. 创建 AIClientProtocol、MockAIClient、AIService。
2. AI 用于计划解释、训练复盘、动作替换建议。
3. 添加 SafetyFilter，拦截医疗诊断、极端饮食、高风险训练建议。
4. AI 网络失败时使用 LocalAdviceTemplate。
5. 默认不发送 HealthKit 原始明细，只发送摘要。
不要做：
1. 不在客户端硬编码生产 API Key。
测试：
1. SafetyFilter 单元测试。
2. AI 失败降级测试。
3. Prompt 输入脱敏测试。
```

## 11. Sprint 8：StoreKit 订阅

目标：

实现 Pro 订阅基础能力。

任务：

1. 配置 StoreKit 文件用于本地测试。
2. 实现 SubscriptionService。
3. 实现 SubscriptionView。
4. 实现恢复购买。
5. 添加 Pro 权益判断。

验收标准：

1. 本地 StoreKit 测试可购买。
2. 恢复购买可用。
3. Pro 功能入口能根据权益展示。
4. 订阅页说明价格、周期、自动续订。

Codex Prompt：

```text
请实现 Sprint 8：StoreKit 订阅。
参考《技术架构文档.md》的 StoreKit 2 架构和《PRD 产品需求文档.md》的 4.9。
要求：
1. 使用 StoreKit 2。
2. 创建 SubscriptionServiceProtocol 和真实实现。
3. 添加本地 StoreKit 配置，产品 ID 为 fitcoach.pro.monthly 和 fitcoach.pro.yearly。
4. 实现订阅页、购买、恢复购买、权益判断。
5. 所有 Pro 入口先只做软提示，不强行阻断 MVP 核心训练。
测试：
1. StoreKit 本地购买测试。
2. 恢复购买测试。
3. Entitlement 判断测试。
```

## 12. Sprint 9：通知、分享、隐私和设置

目标：

补齐上线所需体验和合规入口。

任务：

1. 训练提醒通知。
2. 分享训练完成图。
3. 隐私政策页面。
4. 用户协议页面。
5. 健康免责声明。
6. 删除本地数据。

验收标准：

1. 通知可开关。
2. 分享图不泄露敏感健康数据。
3. 设置页包含隐私政策、用户协议和免责声明。
4. 删除本地数据有二次确认。

Codex Prompt：

```text
请实现 Sprint 9：通知、分享、隐私和设置。
参考《PRD 产品需求文档.md》的上线验收清单。
要求：
1. 使用 UserNotifications 实现训练提醒。
2. 实现训练完成分享图，默认只包含训练标题、时长、完成组数和日期。
3. 设置页添加隐私政策、用户协议、健康免责声明。
4. 添加删除本地数据能力，并二次确认。
5. HealthKit 未授权时提供说明入口。
测试：
1. SettingsViewModel 测试。
2. 删除数据测试。
3. 分享内容脱敏测试。
```

## 13. Sprint 10：测试和 TestFlight

目标：

把 App 从可用提升到可测试发布。

任务：

1. 修复编译警告。
2. 补齐单元测试。
3. 补齐 UI 测试主流程。
4. 做 iPhone SE、大屏 iPhone、深色模式适配。
5. 真机测试 HealthKit。
6. Archive 打包。
7. 上传 TestFlight。

验收标准：

1. 核心单元测试通过。
2. UI 测试覆盖首次启动到完成训练。
3. 无严重布局截断。
4. TestFlight 构建可安装。

Codex Prompt：

```text
请执行 Sprint 10：测试、适配和 TestFlight 准备。
要求：
1. 运行所有测试并修复失败。
2. 增加 UI 测试，覆盖 Onboarding -> 生成计划 -> 开始训练 -> 完成训练 -> 查看总结。
3. 检查 iPhone SE、大屏 iPhone、深色模式布局。
4. 检查所有 HealthKit、通知、订阅权限文案。
5. 准备 TestFlight 手动测试清单。
输出：
1. 修复摘要。
2. 测试结果。
3. 仍需人工在 Xcode 或 App Store Connect 完成的事项。
```

## 14. Sprint 11：App Store 上线

目标：

准备 App Store 审核材料并修复审核问题。

任务：

1. App 名称、图标、截图。
2. App 描述和关键词。
3. 隐私政策 URL。
4. 订阅说明。
5. App 隐私标签。
6. 审核备注。
7. 审核问题修复。

验收标准：

1. App Store Connect 信息完整。
2. 隐私标签与实际数据收集一致。
3. 审核备注说明 HealthKit 和 AI 用途。
4. 通过 App Store 审核。

Codex Prompt：

```text
请协助准备 Sprint 11：App Store 上线材料。
要求：
1. 根据当前 App 功能撰写 App Store 中文标题、副标题、描述、关键词。
2. 撰写审核备注，说明 HealthKit、AI、订阅和健康免责声明。
3. 生成截图文案建议。
4. 检查隐私标签需要声明的数据类型。
5. 列出 App Store Connect 中需要人工填写的字段。
注意：
1. 不夸大健身效果。
2. 不声称治疗疾病。
3. 订阅说明必须清楚。
```

## 15. 通用 Prompt 模板

### 15.1 新功能开发模板

```text
请基于当前代码和项目文档实现以下功能：

功能名称：
目标：
涉及文档：
- 《PRD 产品需求文档.md》
- 《UI/UX 设计规范.md》
- 《技术架构文档.md》

要求：
1.
2.
3.

验收标准：
1.
2.
3.

不要做：
1.
2.

测试：
1. 添加或更新单元测试。
2. 如涉及主流程，添加 UI 测试。
3. 运行测试并报告结果。

完成后请输出：
1. 修改了哪些文件。
2. 如何验证。
3. 是否有未完成风险。
```

### 15.2 Bug 修复模板

```text
请修复以下问题：

现象：
复现步骤：
预期结果：
实际结果：
相关文件或日志：

要求：
1. 先定位根因。
2. 给出最小范围修复。
3. 添加回归测试。
4. 不重构无关代码。

完成后请输出：
1. 根因。
2. 修复内容。
3. 测试结果。
```

### 15.3 UI 优化模板

```text
请优化以下页面 UI：

页面：
目标：
参考文档：《UI/UX 设计规范.md》

要求：
1. 适配 iPhone SE 和大屏 iPhone。
2. 支持浅色和深色模式。
3. 不出现文字截断、重叠、按钮溢出。
4. 保持 Apple 原生交互习惯。
5. 不添加营销页或无意义装饰。

验证：
1. 提供 SwiftUI Preview。
2. 运行 UI 测试或说明手动检查步骤。
```

### 15.4 架构重构模板

```text
请在不改变用户可见行为的前提下重构以下模块：

模块：
当前问题：
目标架构：
参考文档：《技术架构文档.md》

要求：
1. 保持 MVVM + Service + Repository 分层。
2. 不破坏现有测试。
3. 每一步改动尽量小。
4. 重构后补充或更新测试。

完成后请输出：
1. 重构前后差异。
2. 风险点。
3. 测试结果。
```

## 16. 测试计划

### 16.1 单元测试清单

| 模块 | 测试 |
| --- | --- |
| UserProfileRepository | 保存、读取、更新 |
| ExerciseRepository | 种子导入、搜索、筛选 |
| PlanGenerationService | 不同目标、频率、器械生成 |
| SafetyPolicy | 膝盖、腰背、肩部限制 |
| WorkoutSession | 容量计算、完成率 |
| InsightsAggregator | 周趋势、空数据 |
| AIService | 降级、安全过滤、脱敏 |
| SubscriptionService | 权益判断 |

### 16.2 UI 测试清单

1. 首次启动完成 Onboarding。
2. 今日页开始训练。
3. 完成一组训练。
4. 跳过动作。
5. 结束训练并填写 RPE。
6. 查看训练总结。
7. 查看数据页。
8. 打开订阅页。
9. 拒绝 HealthKit 权限后继续训练。

### 16.3 手动测试清单

1. 真机 HealthKit 授权。
2. 真机 HealthKit 写入 workout。
3. 通知授权和提醒触发。
4. StoreKit 沙盒购买。
5. StoreKit 恢复购买。
6. 飞行模式下使用基础功能。
7. 深色模式。
8. 中文长文本布局。
9. 删除本地数据。
10. TestFlight 安装和启动。

## 17. 发布前检查

1. Bundle ID、版本号、Build 号正确。
2. App 图标完整。
3. Launch Screen 正常。
4. Info.plist 权限文案完整。
5. HealthKit capability 已配置。
6. Push Notification 或本地通知说明正确。
7. StoreKit 产品 ID 与 App Store Connect 一致。
8. 隐私政策 URL 可访问。
9. 用户协议 URL 可访问。
10. 审核账号或审核说明准备好。
11. 崩溃日志监控方案准备好。
12. TestFlight 反馈渠道准备好。

## 18. Windows 与 Mac 分阶段验收清单

### 18.1 Windows 阶段每次任务完成前检查

1. 是否更新了相关文档。
2. 是否遵守 SwiftUI、MVVM、SwiftData、Service、Repository 分层。
3. 是否提供 Mock，避免 HealthKit、AI、StoreKit 阻塞开发。
4. 是否写清楚 Mac 必检项。
5. 是否避免声称已经完成无法在 Windows 验证的事项。

### 18.2 云 Mac 阶段每次同步后检查

1. 拉取最新代码。
2. 打开 Xcode 工程。
3. 清理并重新编译。
4. 运行相关单元测试。
5. 运行主流程 UI 测试。
6. 检查 SwiftUI Preview 或模拟器界面。
7. 把编译错误、截图或日志反馈给 Windows 侧 Codex 继续修复。

### 18.3 功能对应验证环境

| 功能 | Windows 可做 | Mac 必须做 |
| --- | --- | --- |
| PRD 和 UI 文档 | 完整编写 | 审阅即可 |
| SwiftUI 页面代码 | 编写和审查 | 编译、预览、模拟器验证 |
| SwiftData 模型 | 编写和审查 | 编译、迁移、真机数据验证 |
| 计划生成规则 | 编写和测试代码 | 运行 XCTest |
| 动作库种子数据 | 编写和校对 | 导入运行验证 |
| HealthKit | 协议、Mock、调用代码 | 真机授权、读取、写入 |
| StoreKit | 协议、订阅页、产品 ID | 沙盒购买、恢复、续订状态 |
| 通知 | 代码和文案 | 真机授权和触发 |
| AI 服务 | Prompt、协议、Mock、网络代码 | 联调和真实网络验证 |
| App Store 上线 | 文案和清单 | Archive、上传、提交审核 |

### 18.4 给 Codex 的固定提醒

后续每次让 Codex 开发 iOS 功能时，可以在 Prompt 末尾加上：

```text
注意：
我当前在 Windows 环境开发，不能本地运行 Xcode、iOS 模拟器、SwiftUI Preview、HealthKit 真机测试或 StoreKit 沙盒测试。
请先完成 Windows 可完成的代码、文档、Mock 和测试用例。
如果有必须在 Mac 上验证的内容，请单独列出 Mac 必检项。
不要声称已经编译通过，除非我提供了云 Mac 的 xcodebuild 或 Xcode 测试结果。
```
