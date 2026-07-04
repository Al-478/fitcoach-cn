# FitCoach CN

面向中国 iPhone 用户的 AI 个性化健身教练 App。

**一句话定位：** 基于目标、器械、时间、训练历史和 HealthKit 数据，生成每日可执行训练计划，并自动复盘长期进步。

---

## 项目状态

| 阶段 | 状态 |
| --- | --- |
| 产品文档 | ✅ 已完成 |
| Windows 开发 | ✅ Sprint 0-9 第一轮代码骨架已完成 |
| 云 Mac 编译 | ⏳ 待启动 |
| TestFlight | ⏳ 待启动 |
| App Store 上线 | ⏳ 待启动 |

---

## 核心功能

### MVP（首版）

- **新手评估**：目标、经验、频率、器械、身体数据，2 分钟完成
- **计划生成**：7 天训练计划，支持家庭 / 健身房 / 无器械
- **今日训练**：打开即见当天训练，一个按钮开始
- **训练执行**：记录重量、次数、组数，休息计时，动作替换
- **动作库**：80+ 中文动作说明、常见错误、替代动作
- **训练总结**：完成度、训练容量、RPE、下次建议
- **HealthKit**：读取步数、心率、体重，写入训练记录
- **数据看板**：周训练次数、容量趋势、体重趋势
- **AI 教练**：计划解释、动作替换、训练复盘
- **Pro 订阅**：AI 周计划、深度复盘、趋势分析

### 不做

- 社区信息流 / 电商 / 视频课平台
- 医疗诊断 / 康复方案
- Apple Watch 独立 App（首版）
- 食物拍照识别

---

## 技术栈

| 层级 | 技术 |
| --- | --- |
| UI | SwiftUI（iOS 17+） |
| 架构 | MVVM + Service + Repository |
| 本地存储 | SwiftData |
| 图表 | Swift Charts |
| 健康数据 | HealthKit |
| 订阅 | StoreKit 2 |
| 通知 | UserNotifications |
| AI | AIClient 协议（可替换），服务端代理优先 |
| 并发 | async/await |
| 测试 | XCTest / XCUITest |
| 日志 | os.Logger |

---

## 项目结构

```text
FitCoach/
├── Sources/FitCoach/App/                # App 入口、路由、环境
├── Sources/FitCoach/Features/           # Onboarding, Today, Plan, WorkoutPlayer,
│                       #   ExerciseLibrary, Insights, Profile, Subscription
├── Sources/FitCoach/Domain/             # Models
├── Sources/FitCoach/Data/               # SwiftData 模型, Repositories, 种子数据
├── Sources/FitCoach/Services/           # HealthKit, AI, PlanGeneration, Notification,
│                       #   Subscription, Analytics
├── Sources/FitCoach/DesignSystem/       # Components, Tokens, Modifiers
├── Resources/          # Info.plist, StoreKit, 隐私政策、用户协议
└── Tests/              # Unit, Integration, UI
```

---

## Windows 阶段（当前）

以下工作可在 Windows 上完成，无需 Xcode：

| 可做 | 说明 |
| --- | --- |
| 产品文档 | PRD、UI/UX 规范、技术架构、开发计划 |
| Swift 源码 | SwiftUI 页面、ViewModel、Model、Service、Repository |
| 文本资产 | 动作库种子数据、隐私政策、用户协议、免责声明 |
| 测试用例 | 单元测试、UI 测试代码、Mock 数据 |
| 接口设计 | AI Prompt、API 协议、后端接口定义 |
| 代码审查 | 静态检查、架构合规、分层完整性 |

### Windows 上不可做

| 不可做 | 原因 |
| --- | --- |
| Xcode 编译 | 需要 macOS |
| iOS 模拟器 / SwiftUI Preview | 需要 Xcode |
| HealthKit 真机权限测试 | 需要 iOS 设备 |
| StoreKit 沙盒购买 | 需要 Xcode + StoreKit 配置 |
| Archive / 签名 / 上传 | 需要 Xcode + 证书 |
| TestFlight / App Store Connect | 需要 Mac + 开发者账号 |

---

## 云 Mac 阶段（必须）

以下必须在云 Mac 或实体 Mac 上完成：

| 必做 | 说明 |
| --- | --- |
| 拉取代码并打开 Xcode 工程 | 从 GitHub clone |
| 编译 Debug / Release | xcodebuild 验证 |
| 模拟器验证 | iPhone SE + 大屏 + 深色模式 |
| 真机测试 | HealthKit 读写、通知触发 |
| StoreKit 沙盒 | 购买、恢复、过期 |
| Archive + TestFlight | 打包上传 |
| App Store Connect | 元数据、截图、审核提交 |

> 详细清单见 [docs/INDEX.md](docs/INDEX.md) → 云 Mac 初始化清单

---

## 从 GitHub 拉取项目

```bash
# 克隆仓库
git clone https://github.com/Al-478/fitcoach-cn.git

# 进入项目
cd fitcoach-cn

# 查看分支
git branch -a
```

**云 Mac 上首次拉取后的操作：**
1. 安装 XcodeGen：`brew install xcodegen`
2. 在项目根目录运行：`xcodegen generate`
3. 用 Xcode 打开生成的 `FitCoach.xcodeproj`
4. 配置 Signing & Capabilities
5. 选择模拟器或真机，运行

---

## Sprint 开发方式

本项目按 **文档驱动 + 小步提交 + 每 Sprint 可运行** 方式推进。

每个 Sprint 的任务包含：
1. 目标
2. 涉及文件
3. 验收标准（Windows 可检查项 + Mac 必检项）
4. 不要做的范围
5. 测试要求

### Sprint 总览

| Sprint | 周期 | 目标 |
| --- | --- | --- |
| Sprint -1 | 1-2 天 | 协作环境准备 |
| Sprint 0 | 2-3 天 | XcodeGen 项目、基础架构、代码规范 ✅ |
| Sprint 1 | 1 周 | Onboarding 和用户资料 ✅ |
| Sprint 2 | 1 周 | 动作库和本地种子数据 ✅ |
| Sprint 3 | 1 周 | 规则计划生成和今日页 ✅ |
| Sprint 4 | 1 周 | 训练执行和训练总结 ✅ |
| Sprint 5 | 1 周 | 数据看板和 Swift Charts ✅ |
| Sprint 6 | 1 周 | HealthKit 接入草案 + Mock ✅ |
| Sprint 7 | 1 周 | AI 教练和降级策略 ✅ |
| Sprint 8 | 1 周 | StoreKit 订阅草案 + Mock ✅ |
| Sprint 9 | 1 周 | 通知、分享、隐私和设置 ✅ |
| Sprint 10 | 1-2 周 | 测试、适配、TestFlight |
| Sprint 11 | 1 周 | App Store 审核材料与修复 |

---

## 文档索引

| 文档 | 内容 |
| --- | --- |
| [市场调研报告](市场调研报告.md) | 用户问题、竞品分析、产品定位、MVP 范围 |
| [PRD 产品需求文档](PRD%20产品需求文档.md) | 功能定义、用户故事、验收标准、埋点指标 |
| [UI/UX 设计规范](UIUX%20设计规范.md) | 页面结构、视觉风格、组件规范、文案规范 |
| [技术架构文档](技术架构文档.md) | 技术栈、MVVM 分层、数据模型、AI/HealthKit 架构 |
| [Codex 开发计划](Codex%20开发计划.md) | Sprint 拆分、Prompt 模板、测试计划、发布检查 |
| [docs/INDEX.md](docs/INDEX.md) | 文档导航 + 云 Mac 初始化清单 |

---

## 给 Codex 的固定提示

```
我当前在 Windows 环境开发，不能本地运行 Xcode、iOS 模拟器、
SwiftUI Preview、HealthKit 真机测试或 StoreKit 沙盒测试。
请先完成 Windows 可完成的代码、文档、Mock 和测试用例。
如果有必须在 Mac 上验证的内容，请单独列出 Mac 必检项。
不要声称已经编译通过，除非我提供了云 Mac 的 xcodebuild 或 Xcode 测试结果。
```

---

## 许可证

待定（Sprint 11 确认）
