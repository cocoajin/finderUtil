import AppKit
import FinderSync

final class FinderSync: FIFinderSync {
    private let icon: NSImage = {
        let image = NSImage(
            systemSymbolName: "terminal",
            accessibilityDescription: "FinderUtil"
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

    override var toolbarItemName: String { "FinderUtil" }
    override var toolbarItemToolTip: String { "FinderUtil" }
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
        sendRequest(.parent, directory: FIFinderSyncController.default().targetedURL())
    }

    @objc private func copyPath(_ sender: Any?) {
        let controller = FIFinderSyncController.default()
        if let selected = controller.selectedItemURLs(), !selected.isEmpty, selected.allSatisfy(\.isFileURL) {
            FinderRequest.copyPaths(selected.map(\.path))
        } else if let directory = controller.targetedURL(), directory.isFileURL {
            FinderRequest.copyPaths([directory.path])
        } else {
            // 监控范围外没有路径，才交给主应用向 Finder 查询。
            sendRequest(.copy, directory: nil)
        }
    }

    @objc private func openInTerminal(_ sender: Any?) {
        sendRequest(.open, directory: FIFinderSyncController.default().targetedURL())
    }

    private func sendRequest(_ action: FinderRequest.Action, directory: URL?) {
        // 已有目录时打开终端不依赖窗口状态，也不用查询窗口列表。
        let needsWindow = action != .open || directory?.isFileURL != true
        let windowID = needsWindow ? FinderRequest.frontFinderWindowID() : nil
        guard let requestURL = FinderRequest.makeURL(for: action, directory: directory, windowID: windowID) else {
            NSSound.beep()
            return
        }

        // 明确打开当前扩展所属的应用，避免系统选中旧版本或开发目录中的副本。
        let applicationURL = Bundle.main.bundleURL
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = false
        configuration.hides = true
        configuration.addsToRecentItems = false
        configuration.allowsRunningApplicationSubstitution = false
        NSWorkspace.shared.open([requestURL], withApplicationAt: applicationURL, configuration: configuration) { _, error in
            if error != nil {
                NSSound.beep()
            }
        }
    }
}
