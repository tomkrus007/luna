# 经验教训

## Widget 无法在系统中被搜索到

- 不要手写 `NSExtensionPrincipalClass`。当前 Xcode 自带的 macOS Widget 模板只保留 `NSExtensionPointIdentifier = com.apple.widgetkit-extension`。
- Widget 入口优先保持和 Apple 模板一致：`@main` 放在 `WidgetBundle` 上，具体 `Widget` 类型不要直接承担扩展入口。
- 不能拿仓库文档里的“已知 Bug”直接当事实，先对照当前文件。这个项目里 `application-groups` 不是空数组，而是键本身缺失。
- 只让 Widget target 编出 `.appex` 还不够；系统图库还依赖扩展自己的资源包。这个项目之前的 `.appex` 没有 `Contents/Resources`，修复后必须至少能看到 `AppIcon.icns` 和 `Assets.car`。
- 如果产品本来就不共享数据，就不要继续保留 App Group 配置和“伪共享”文档；证书能力和运行事实不一致时，优先删掉共享设计，回到各自独立下载与缓存。
- unsigned CI 产物不要走 `xcodebuild -exportArchive` 这条导出链路；对 macOS Widget 来说，直接从 `.xcarchive/Products/Applications/*.app` 打包更接近本地可注册产物。
- `CODE_SIGNING_ALLOWED=NO` 产出的 `.app` / `.appex` 是完全未签名的 bundle（`codesign -dv` 显示 `Sealed Resources=none`、`Info.plist=not bound`）。这种产物即使启动过，`pluginkit` 也不会注册扩展，小组件库里必然搜不到；本机 Xcode 构建有开发签名，所以一直正常。
- 修复方式：archive 之后先对 `.appex`、再对主 `.app` 逐层 ad-hoc 签名，并保留各自 entitlements，最后用 `codesign --verify --deep --strict` 校验。签名后的 bundle 启动一次即可被 `pluginkit` 注册。
