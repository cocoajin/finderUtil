import AppKit

// 扩展和主应用共用同一套请求格式；不把文件名拼到命令或脚本里。
struct FinderRequest {
    enum Action: String { case open, parent, copy }

    let action: Action
    let path: String?
    let windowID: CGWindowID?

    static func makeURL(for action: Action, directory: URL?, windowID: CGWindowID?) -> URL? {
        var components = URLComponents()
        components.scheme = "finderutil"
        components.host = action.rawValue
        var items: [URLQueryItem] = []
        if let directory, directory.isFileURL {
            items.append(URLQueryItem(name: "path", value: directory.path))
        }
        if let windowID {
            items.append(URLQueryItem(name: "window", value: String(windowID)))
        }
        guard !items.isEmpty else { return nil }
        components.queryItems = items
        return components.url
    }

    init?(_ url: URL) {
        guard let parts = URLComponents(url: url, resolvingAgainstBaseURL: false),
              parts.scheme == "finderutil", let host = parts.host, let action = Action(rawValue: host),
              parts.user == nil, parts.password == nil, parts.port == nil,
              parts.path.isEmpty, parts.fragment == nil else { return nil }

        var path: String?
        var windowID: CGWindowID?
        for item in parts.queryItems ?? [] {
            guard let value = item.value else { return nil }
            switch item.name {
            case "path" where path == nil && value.hasPrefix("/") && !value.utf8.contains(0):
                path = value
            case "window" where windowID == nil:
                guard let id = CGWindowID(value), id != kCGNullWindowID else { return nil }
                windowID = id
            default:
                return nil
            }
        }
        // 缺少路径时，只能在原 Finder 窗口中查询；不能随意取当前最前窗口。
        guard path != nil || windowID != nil,
              action != .copy || (path == nil && windowID != nil) else { return nil }
        self.action = action
        self.path = path
        self.windowID = windowID
    }

    // 仅使用窗口编号，不读取窗口标题或屏幕图像。不要将此编号当作 AppleScript 窗口 ID。
    static func frontFinderWindowID() -> CGWindowID? {
        guard let finder = NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.finder").first,
              let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements],
                                                       kCGNullWindowID) as? [[String: Any]] else { return nil }
        let front = windows.first {
            $0[kCGWindowOwnerPID as String] as? pid_t == finder.processIdentifier &&
            $0[kCGWindowLayer as String] as? Int == 0
        }
        return front?[kCGWindowNumber as String] as? CGWindowID
    }

    static func copyPaths(_ paths: [String]) {
        guard !paths.isEmpty else { return }
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        if !pasteboard.setString(paths.joined(separator: "\n"), forType: .string) {
            NSSound.beep()
        }
    }
}
