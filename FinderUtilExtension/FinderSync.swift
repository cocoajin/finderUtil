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
        return menu
    }

    @objc private func copyPath(_ sender: Any?) {
        guard let directoryURL = FIFinderSyncController.default().targetedURL() else {
            NSSound.beep()
            return
        }

        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        if !pasteboard.setString(directoryURL.path, forType: .string) {
            NSSound.beep()
        }
    }

    @objc private func openInTerminal(_ sender: Any?) {
        guard let directoryURL = FIFinderSyncController.default().targetedURL() else {
            NSSound.beep()
            return
        }

        var request = URLComponents()
        request.scheme = "finderutil"
        request.host = "open"
        request.queryItems = [URLQueryItem(name: "path", value: directoryURL.path)]

        guard let requestURL = request.url else {
            NSSound.beep()
            return
        }

        NSWorkspace.shared.open(requestURL, configuration: .init()) { _, error in
            if error != nil {
                NSSound.beep()
            }
        }
    }
}
