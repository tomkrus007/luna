# AGENTS.md — LunaCalendar

macOS 状态栏万年历应用，Swift 6 + SwiftUI，含 WidgetKit 扩展。

## 构建系统

**源文件是 `project.yml`（XcodeGen），但构建使用的是 `LunaCalendar.xcodeproj/project.pbxproj`。**

- 修改版本号必须同时改两个文件，否则只改 `project.yml` 不生效：
  - `project.yml` → `MARKETING_VERSION` / `CURRENT_PROJECT_VERSION`
  - `LunaCalendar.xcodeproj/project.pbxproj` → 同字段，共 2 处（Debug + Release）
- 重新生成 xcodeproj：`xcodegen generate`（需安装 XcodeGen）
- CI 从 `project.pbxproj` 读取版本号，不从 `project.yml` 读取

## 构建与发布

```bash
# 本地构建（不签名）
xcodebuild -project LunaCalendar.xcodeproj \
  -scheme LunaCalendar -configuration Release \
  -archivePath ./build/LunaCalendar.xcarchive \
  CODE_SIGN_IDENTITY="-" CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO archive

# 打包 DMG（CI 自动执行，本地可参考 .github/workflows/build.yml）
```

CI（GitHub Actions）在推送 `main` 后自动构建 aarch64 + x86_64 两个架构并发布 GitHub Release。

## 项目结构

```
App/                    应用入口、AppDelegate（NSApp.setActivationPolicy(.accessory)）
Features/Calendar/      日历窗口 View + ViewModel
Features/MenuBar/       状态栏图标/文字
Features/Settings/      设置页面、SettingsStore（UserDefaults 持久化）
Services/CalendarEngine/ 公历网格生成（CalendarGridBuilder）、农历转换（CalendarConverter）
Services/Holiday/       节假日服务（HolidayService actor + HolidayCacheStore）
Shared/                 AppGroupSupport、AppRoute（URL Scheme）、共享 Models
WidgetExtension/        WidgetKit 扩展（独立编译目标）
Config/                 Info.plist × 2、Entitlements × 2
```

**Widget 扩展编译条件**：`SWIFT_ACTIVE_COMPILATION_CONDITIONS = WIDGET_EXTENSION`。用 `#if WIDGET_EXTENSION` 或 `#if !WIDGET_EXTENSION` 区分主应用与 Widget 专属代码。

## 已知 Bug / 注意事项

### Widget 无法读取 App Group 共享数据
`Config/LunaCalendarWidget.entitlements` 中 `application-groups` 为**空数组**：
```xml
<key>com.apple.security.application-groups</key>
<array/>   ← 缺少 "group.luna.calendar"
```
App Group ID 应为 `group.luna.calendar`（见 `AppGroupSupport.identifier`）。修复方式：
```xml
<array>
    <string>group.luna.calendar</string>
</array>
```
同时确认主应用 entitlements（`Config/LunaCalendar.entitlements`）也包含相同 App Group ID。

### Widget 在系统搜索不到
- `Config/Widget-Info.plist` 的 `CFBundleDisplayName` 已改为 `万年历`（中文，便于搜索）
- Widget Extension Bundle ID 必须以主应用 Bundle ID 为前缀：`com.tom.LunaCalendar.WidgetExtension` ✅
- 重装后若仍搜索不到，可执行：`killall NotificationCenter` 强制刷新系统 Widget 注册

### WidgetKit 节假日刷新触发
`HolidayCacheStore.save()` 中触发 Widget 刷新受编译条件保护：
```swift
#if canImport(WidgetKit) && !WIDGET_EXTENSION
WidgetCenter.shared.reloadTimelines(ofKind: "LunaCalendarWidget")
#endif
```

## 节假日数据

- 远程源：`https://cdn.jsdelivr.net/gh/NateScarlet/holiday-cn@master/{year}.json`
- 本地缓存：App Group 容器 `HolidayCache/holiday_{year}.json`（通过 `SharedContainer.rootDirectory()`）
- 刷新策略：缓存命中后台异步刷新，间隔 ≥ 12 小时（`shouldRefresh` 判断）
- 共享元数据：`HolidayCache/shared-metadata.json`（记录选中日期、节假日更新年份、刷新时间戳）

## App Route（URL Scheme）

URL Scheme `luna-calendar://` 用于 Widget 点击跳转主应用并定位到指定日期。见 `Shared/AppRoute.swift`。

## 代码约定

- Swift 6 并发：`HolidayService` 是 `actor`，`CalendarViewModel` 用 `@MainActor`
- 无测试套件，无 linter 配置
- SwiftUI 视图在 macOS 14+ API（`containerBackground`、`.widgetURL` 等）
- `SettingsStore` 用 `@AppStorage` / `UserDefaults` 持久化，通过 `@ObservedObject` 注入视图
