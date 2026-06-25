# Widget CI 与 DMG 修复设计

## 目标

- 去掉主 App 与 Widget 的 App Group 共享数据依赖。
- 保持主 App 与 Widget 各自独立下载并缓存节假日数据。
- 修复 GitHub Actions 产物中 Widget 无法注册的问题。
- 生成的 DMG 中包含 `/Applications` 替身，便于拖拽安装。

## 现状问题

- 当前 `application-groups` 配置与实际发版证书能力不匹配，正式产物并未稳定使用共享容器。
- 现有 CI workflow 先 `archive`，再走 `xcodebuild -exportArchive` 导出 unsigned macOS App。这条路径和本地调试/本地 archive 后直接取 `.app` 的路径不一致，容易破坏 Widget 扩展注册条件。
- 当前 DMG 只是简单把 `.app` 打包进去，没有 `/Applications` 符号链接。

## 方案

### 1. 去掉 App Group 依赖

- 删除主 App 和 Widget entitlements 中的 `com.apple.security.application-groups`。
- 保留普通沙盒和网络权限。

### 2. 改为独立缓存

- 删除 `Shared/AppGroupSupport.swift` 中对共享容器的依赖，改成基于当前进程沙盒目录的本地缓存目录。
- `HolidayCacheStore` 继续使用同一套读写接口，但实际落盘到各自进程自己的缓存目录。
- 主 App 和 Widget 的数据拉取逻辑保持现有行为：
  - 主 App 命中缓存后后台刷新。
  - Widget 读取自己的缓存，必要时自己下载。

### 3. 修复 CI 产物路径

- GitHub Actions 保留 `xcodebuild archive`。
- 不再执行 `xcodebuild -exportArchive`。
- 直接使用 `build/LunaCalendar.xcarchive/Products/Applications/LunaCalendar.app` 作为 DMG 输入。
- 这样 CI 产物结构更接近本地 archive 后的可运行 App，避免导出阶段破坏 Widget 扩展。

### 4. 生成带 `/Applications` 替身的 DMG

- 先创建一个临时目录。
- 将 `LunaCalendar.app` 拷贝进去。
- 在临时目录中创建指向 `/Applications` 的符号链接。
- 用这个目录作为 `hdiutil create` 的 `-srcfolder` 输入生成最终 DMG。

## 验证

- 本地构建成功。
- 构建产物中的 `.appex` 仍包含独立 `Contents/Resources/AppIcon.icns` 与 `Assets.car`。
- workflow 生成的 DMG 目录结构中同时包含 `LunaCalendar.app` 与 `Applications` 符号链接。
- 安装 CI 产物后，系统小组件管理窗口可以搜索到“万年历”。
