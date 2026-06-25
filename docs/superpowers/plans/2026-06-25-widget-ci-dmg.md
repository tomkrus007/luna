# Widget CI 与 DMG 修复 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 去掉 App Group 共享依赖，修复 CI 产物中的 Widget 注册问题，并生成带 `/Applications` 替身的 DMG。

**Architecture:** 节假日缓存继续复用现有 `HolidayCacheStore` 接口，但底层只使用当前进程自己的沙盒目录，不再依赖共享容器。CI 直接从 `.xcarchive` 中取 `.app` 打包，并通过临时目录加 `/Applications` 符号链接生成 DMG。

**Tech Stack:** Swift 6、SwiftUI、WidgetKit、XcodeGen、GitHub Actions、shell

---

### Task 1: 去掉共享容器依赖

**Files:**
- Modify: `Shared/AppGroupSupport.swift`
- Modify: `Services/Holiday/HolidayService.swift`
- Modify: `Config/LunaCalendar.entitlements`
- Modify: `Config/LunaCalendarWidget.entitlements`

- [ ] **Step 1: 将缓存目录语义改为本地沙盒**
- [ ] **Step 2: 更新节假日缓存读写调用到新的本地缓存目录接口**
- [ ] **Step 3: 删除两个 entitlements 中的 application-groups**
- [ ] **Step 4: 运行本地构建验证主 App 和 Widget 都能编译**

### Task 2: 修复 CI 打包链路

**Files:**
- Modify: `.github/workflows/build.yml`
- Create: `scripts/create_dmg.sh`

- [ ] **Step 1: 删除 workflow 中的 exportArchive 路径**
- [ ] **Step 2: 新增基于 `.xcarchive/Products/Applications/LunaCalendar.app` 的 DMG 打包脚本**
- [ ] **Step 3: 在 DMG 临时目录中加入 `/Applications` 符号链接**
- [ ] **Step 4: 运行脚本本地验证 DMG 内容结构**

### Task 3: 收尾验证

**Files:**
- Modify: `docs/lessons.md`

- [ ] **Step 1: 记录这次 CI 与本地产物差异教训**
- [ ] **Step 2: 运行完整本地验证命令**
- [ ] **Step 3: 汇总剩余风险，只保留无法在当前沙箱验证的部分**
