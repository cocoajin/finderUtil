import AppKit
import FinderSync

final class FinderSync: FIFinderSync {
    private let icon: NSImage = {
        let image = NSImage(
            systemSymbolName: "terminal",
            accessibilityDescription: "Open Terminal Here"
        ) ?? NSImage(named: NSImage.actionTemplateName)!
        image.isTemplate = true
        return image
    }()

    override init() {
        super.init()
        FIFinderSyncController.default().directoryURLs = [
            FileManager.default.homeDirectoryForCurrentUser,
            URL(fileURLWithPath: "/Volumes", isDirectory: true)
        ]
    }

    override var toolbarItemName: String { "Open Terminal Here" }
    override var toolbarItemToolTip: String { "Open Terminal in this Finder folder" }
    override var toolbarItemImage: NSImage { icon }

    override func menu(for menuKind: FIMenuKind) -> NSMenu? {
        guard menuKind == .toolbarItemMenu else { return nil }

        let menu = NSMenu(title: "FinderUtil")
        let item = NSMenuItem(
            title: "Open in Terminal",
            action: #selector(openInTerminal(_:)),
            keyEquivalent: ""
        )
        item.target = self
        item.image = icon
        menu.addItem(item)

        let copyItem = NSMenuItem(
            title: "Copy Path",
            action: #selector(copyPath(_:)),
            keyEquivalent: ""
        )
        copyItem.target = self
        let copyIcon = NSImage(
            systemSymbolName: "doc.on.clipboard",
            accessibilityDescription: "Copy Path"
        )
        copyIcon?.isTemplate = true
        copyItem.image = copyIcon
        menu.addItem(copyItem)

        let parentItem = NSMenuItem(
            title: "Go Parent Folder",
            action: #selector(goToParentFolder(_:)),
            keyEquivalent: ""
        )
        parentItem.target = self
        parentItem.image = NSImage(systemSymbolName: "arrow.up", accessibilityDescription: "Go Parent Folder")
        parentItem.image?.isTemplate = true
        menu.insertItem(parentItem, at: 0)
        return menu
    }

    @objc private func goToParentFolder(_ sender: NSMenuItem) {
        // 让主应用操作 Finder 当前窗口，不依赖监控目录中可能为空的路径。
        sendRequest(action: "parent", directoryURL: nil)
    }

    @objc private func copyPath(_ sender: Any?) {
        let controller = FIFinderSyncController.default()
        let selectedURLs = controller.selectedItemURLs() ?? []
        // 优先复制所选项目的完整路径；多选时按行分隔，无选择时回退到当前目录。
        let urls = selectedURLs.isEmpty ? controller.targetedURL().map { [$0] } ?? [] : selectedURLs
        guard !urls.isEmpty else {
            NSSound.beep()
            return
        }

        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        if !pasteboard.setString(urls.map(\.path).joined(separator: "\n"), forType: .string) {
            NSSound.beep()
        }
    }

    @objc private func openInTerminal(_ sender: Any?) {
        guard let directoryURL = FIFinderSyncController.default().targetedURL() else {
            NSSound.beep()
            return
        }

        sendRequest(action: "open", directoryURL: directoryURL)
    }

    private func sendRequest(action: String, directoryURL: URL?) {
        var request = URLComponents()
        request.scheme = "finderutil"
        request.host = action
        if let directoryURL {
            request.queryItems = [URLQueryItem(name: "path", value: directoryURL.path)]
        }

        guard let requestURL = request.url else {
            NSSound.beep()
            return
        }

        // 明确打开当前扩展所属的应用，避免系统选中旧版本或开发目录中的副本。
        let applicationURL = Bundle.main.bundleURL
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        NSWorkspace.shared.open([requestURL], withApplicationAt: applicationURL, configuration: .init()) { _, error in
            if error != nil {
                NSSound.beep()
            }
        }
    }
}
