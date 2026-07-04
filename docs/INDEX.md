# 文档索引

FitCoach CN 项目文档导航。

---

## 核心文档

| 文档 | 路径 | 版本 | 内容 |
| --- | --- | --- | --- |
| 市场调研报告 | `../市场调研报告.md` | v1.0 | 用户问题、竞品分析、产品定位、风险、MVP 范围 |
| PRD 产品需求文档 | `../PRD 产品需求文档.md` | v1.0 | 功能定义、用户故事、验收标准、埋点指标、上线清单 |
| UI/UX 设计规范 | `../UIUX 设计规范.md` | v1.0 | 页面结构、视觉风格、组件规范、文案规范、可访问性 |
| 技术架构文档 | `../技术架构文档.md` | v1.1 | 技术栈、MVVM 分层、数据模型、AI/HealthKit/StoreKit 架构 |
| Codex 开发计划 | `../Codex 开发计划.md` | v1.1 | Sprint 拆分、Prompt 模板、测试计划、分阶段验收 |
| README | `../README.md` | v1.0 | 项目概述、技术栈、Sprint 总览、协作方式 |

---

## 文档阅读顺序

### 新人入门

1. `README.md` → 了解项目是什么
2. `市场调研报告.md` → 理解为什么做
3. `PRD 产品需求文档.md` → 知道要做什么功能
4. `UIUX 设计规范.md` → 了解界面长什么样
5. `技术架构文档.md` → 知道怎么做
6. `Codex 开发计划.md` → 知道怎么推进

### Codex 开发时

每次开发一个功能：
1. 先看 `Codex 开发计划.md` → 找到对应 Sprint 的 Prompt
2. 参考 `PRD 产品需求文档.md` → 确认验收标准
3. 参考 `UIUX 设计规范.md` → 确认页面和组件规范
4. 参考 `技术架构文档.md` → 确认分层和接口

---

## 后续文档规划

以下文档将在对应 Sprint 中创建：

| 文档 | Sprint | 内容 |
| --- | --- | --- |
| `Sources/FitCoach/Data/SeedData/ExerciseSeedData.swift` | Sprint 2 | 80+ 个中文动作数据 |
| `Resources/PrivacyPolicy.md` | Sprint 9 | 隐私政策文案 |
| `Resources/TermsOfService.md` | Sprint 9 | 用户协议文案 |
| `Resources/HealthDisclaimer.md` | Sprint 9 | 健康免责声明 |
| `docs/MacVerificationChecklist.md` | Sprint 9 | 云 Mac 编译、权限、订阅和手动验证清单 |
| TestFlight 测试清单.md | Sprint 10 | 手动测试步骤 |
| App Store 上线清单.md | Sprint 11 | 审核材料和步骤 |

---

## 云 Mac 初始化清单

以下是在云 Mac（或实体 Mac）上首次启动项目时必须完成的事项。

### 1. 基础环境

| 检查项 | 说明 |
| --- | --- |
| macOS 版本 | 建议 macOS 15（Sequoia）或最新的 macOS 14 |
| Xcode | 最新稳定版，从 Mac App Store 安装 |
| Command Line Tools | `xcode-select --install` |
| Git | 系统自带或 `brew install git` |
| GitHub 登录 | `gh auth login` 或 Xcode → Settings → Accounts → GitHub |

### 2. Apple Developer 账号

| 检查项 | 说明 |
| --- | --- |
| 账号类型 | 个人或组织（需付费 $99/年） |
| 账号状态 | 已激活，协议已签署 |
| 团队 ID | 在 `developer.apple.com/account` 查看 |
| App Store Connect 访问 | `appstoreconnect.apple.com` 可登录 |

### 3. 项目拉取与打开

```bash
git clone https://github.com/Al-478/fitcoach-cn.git
cd fitcoach-cn
brew install xcodegen
xcodegen generate
open FitCoach.xcodeproj
```

### 4. Xcode 工程配置

| 配置项 | 建议值 | 说明 |
| --- | --- | --- |
| Bundle ID | `com.al478.fitcoach` 或你的域名反转 | 需与 App Store Connect 一致 |
| Team | 选择你的 Apple Developer 团队 | Signing & Capabilities 中设置 |
| Deployment Target | iOS 17.0 | 最低支持版本 |
| Swift Language Version | Swift 6 或 5.x | 与代码一致 |

### 5. Signing & Capabilities

在 Xcode → Target → Signing & Capabilities 中添加：

| Capability | 用途 | Sprint |
| --- | --- | --- |
| HealthKit | 读取健康数据、写入训练记录 | Sprint 6 |
| Background Modes | 后台 HealthKit 数据更新（可选） | Sprint 6 |

不需要的 Capabilities（首版）：
- Push Notifications（使用本地通知即可）
- SiriKit
- WidgetKit
- App Groups

### 6. HealthKit 配置

| 配置项 | 说明 |
| --- | --- |
| Info.plist - `NSHealthShareUsageDescription` | "FitCoach 读取你的活动数据用于生成更适合你的训练建议。你的健康数据不会离开设备或被用于广告。" |
| Info.plist - `NSHealthUpdateUsageDescription` | "FitCoach 将你的训练记录写入 Apple Health，方便你在同一处查看所有健康数据。" |
| 读取类型 | `HKQuantityTypeIdentifier.stepCount`, `.activeEnergyBurned`, `.heartRate`, `.bodyMass` |
| 写入类型 | `HKWorkoutTypeIdentifier` |

> 注意：如果文案需要修改，在 `Info.plist` 中更新即可，不需要在 Xcode UI 中操作。

### 7. StoreKit 配置

| 配置项 | 说明 |
| --- | --- |
| 产品 ID（月） | `fitcoach.pro.monthly` |
| 产品 ID（年） | `fitcoach.pro.yearly` |
| StoreKit 配置文件 | `FitCoach.storekit`（本地测试用） |
| App Store Connect 商品 | 需在 App Store Connect → 订阅 中创建相同 ID 的商品 |

### 8. TestFlight 准备

| 步骤 | 说明 |
| --- | --- |
| 1. 在 App Store Connect 创建 App 记录 | Bundle ID 必须匹配 |
| 2. 在 Xcode 中 Archive | Product → Archive |
| 3. 上传到 App Store Connect | Distribute App → TestFlight |
| 4. 添加测试员 | App Store Connect → TestFlight → Internal Testing |
| 5. 等待审核 | 首次上传可能需要审核 |
| 6. 测试员安装 TestFlight App | 通过邀请链接安装 |

### 9. 首次编译检查

在终端运行以下命令验证：

```bash
xcodegen generate
xcodebuild -scheme FitCoach -destination 'platform=iOS Simulator,name=iPhone 15' build
xcodebuild -scheme FitCoachTests -destination 'platform=iOS Simulator,name=iPhone 15' test
xcodebuild -scheme FitCoachUITests -destination 'platform=iOS Simulator,name=iPhone 15' test
```

### 10. 权限文案汇总

以下权限文案需在 `Info.plist` 中出现：

| Key | 中文文案 |
| --- | --- |
| `NSHealthShareUsageDescription` | FitCoach 读取你的活动数据用于生成更适合你的训练建议。 |
| `NSHealthUpdateUsageDescription` | FitCoach 将你的训练记录写入 Apple Health。 |

> 首版不使用相机、麦克风、位置等权限，无需配置。

---

## 参考链接

| 资源 | URL |
| --- | --- |
| SwiftUI | https://developer.apple.com/documentation/swiftui |
| SwiftData | https://developer.apple.com/documentation/swiftdata |
| HealthKit | https://developer.apple.com/documentation/healthkit |
| StoreKit | https://developer.apple.com/documentation/storekit |
| Swift Charts | https://developer.apple.com/documentation/charts |
| Human Interface Guidelines | https://developer.apple.com/design/human-interface-guidelines/ |
| App Store Review Guidelines | https://developer.apple.com/app-store/review/guidelines/ |
| HealthKit Privacy | https://developer.apple.com/documentation/healthkit/protecting-user-privacy |
