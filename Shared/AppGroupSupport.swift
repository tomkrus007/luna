import Foundation

enum LocalCacheContainer {
    static func rootDirectory() -> URL {
        let fileManager = FileManager.default
        let applicationSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        let bundleIdentifier = Bundle.main.bundleIdentifier ?? "LunaCalendar"
        let target = applicationSupport
            .appendingPathComponent(bundleIdentifier, isDirectory: true)
            .appendingPathComponent("HolidayCache", isDirectory: true)
        try? fileManager.createDirectory(at: target, withIntermediateDirectories: true)
        return target
    }
}

extension Notification.Name {
    static let holidayDataDidRefresh = Notification.Name("holidayDataDidRefresh")
}
