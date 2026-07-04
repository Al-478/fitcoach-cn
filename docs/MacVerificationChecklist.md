# 云 Mac 验证清单

当前代码在 Windows 阶段创建，不能声称已通过 Xcode 编译。云 Mac 必须完成以下验证。

## 初始化

1. 安装最新稳定版 Xcode。
2. 安装 XcodeGen：`brew install xcodegen`。
3. 在项目根目录运行：`xcodegen generate`。
4. 用 Xcode 打开 `FitCoach.xcodeproj`。
5. 设置 Apple Developer Team、Bundle ID 和 Signing。

## 命令验证

```bash
xcodegen generate
xcodebuild -scheme FitCoach -destination 'platform=iOS Simulator,name=iPhone 15' build
xcodebuild -scheme FitCoachTests -destination 'platform=iOS Simulator,name=iPhone 15' test
xcodebuild -scheme FitCoachUITests -destination 'platform=iOS Simulator,name=iPhone 15' test
```

## Capabilities

1. 开启 HealthKit capability。
2. 如使用通知，确认 UserNotifications 权限文案。
3. 配置 StoreKit 本地配置或 App Store Connect 商品。

## 必检功能

1. 首次启动进入 Onboarding。
2. 完成评估后生成 7 天计划并进入今日页。
3. 今日页首屏能看到“开始训练”。
4. 动作库能搜索、筛选、进入详情。
5. 训练执行页能完成组记录、跳过动作、结束确认。
6. 总结页能选择 RPE 并展示容量。
7. 数据页在有/无训练记录时都不崩溃。
8. HealthKit 授权、拒绝授权、读取摘要、写入 workout 真机验证。
9. StoreKit 沙盒购买、恢复购买、订阅过期状态验证。
10. 删除本地数据有二次确认。

## 布局检查

1. iPhone SE。
2. iPhone 15/15 Pro Max。
3. 深色模式。
4. 动态字体较大字号。
5. 中文长文本不截断、不重叠。
