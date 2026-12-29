import SwiftUI

@main
struct FinderUtilApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onOpenURL { requestURL in
                    appDelegate.handleURL(requestURL)
                }
        }
        .windowResizability(.contentSize)
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var pendingOpens = 0

    func handleURL(_ requestURL: URL) {
        guard let request = FinderRequest(requestURL) else { return }
        NSApp.hide(nil)
        if request.action == .open, let path = request.path {
            openTerminal(at: path)
            return
        }
        performFinderAction(request)
    }

    private func openTerminal(at path: String) {
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: path, isDirectory: &isDirectory),
              isDirectory.boolValue else {
            showError("Folder not found", detail: path)
            return
        }

        // 仍由主应用打开目录，避免沙盒扩展无法向终端授予目录访问权限。
        let directory = URL(fileURLWithPath: path, isDirectory: true)
        let terminal = URL(fileURLWithPath: "/System/Applications/Utilities/Terminal.app", isDirectory: true)
        pendingOpens += 1
        NSWorkspace.shared.open([directory], withApplicationAt: terminal, configuration: .init()) { _, error in
            DispatchQueue.main.async {
                self.pendingOpens -= 1
                if let error {
                    self.showError("Could not open Terminal", detail: error.localizedDescription)
                } else {
                    self.finish()
                }
            }
        }
    }

    private func finish() {
        if pendingOpens == 0 { NSApp.terminate(nil) }
    }

    private func performFinderAction(_ request: FinderRequest) {
        if let expected = request.windowID, FinderRequest.frontFinderWindowID() != expected {
            finish()
            return
        }
        // 首次询问自动化权限时用户可能切换了窗口，先取快照，再复核窗口编号。
        let selection = request.action == .copy ? """
            set selectedItems to selection as list
            if (count of selectedItems) > 0 then
                set paths to {}
                repeat with selectedItem in selectedItems
                    set end of paths to (get URL of selectedItem)
                end repeat
                if (id of front Finder window) is not windowNumber then return {}
                return {windowNumber, paths}
            end if
            """ : ""
        let source = """
        tell application "Finder"
            if (count of Finder windows) is 0 then return {}
            set windowNumber to id of front Finder window
            \(selection)
            set currentFolder to target of Finder window id windowNumber
            return {windowNumber, {(get URL of currentFolder)}}
        end tell
        """
        guard let result = runFinderScript(source) else { return }
        if let expected = request.windowID, FinderRequest.frontFinderWindowID() != expected {
            finish()
            return
        }
        guard let id = result.atIndex(1)?.int32Value, id > 0,
              let items = result.atIndex(2), items.numberOfItems > 0 else {
            finish()
            return
        }

        var paths: [String] = []
        for index in 1...items.numberOfItems {
            guard let string = items.atIndex(index)?.stringValue,
                  let url = URL(string: string), url.isFileURL, url.path.hasPrefix("/") else {
                showError("Could not read Finder path", detail: "Select a file or folder and try again.")
                return
            }
            paths.append(url.path)
        }

        switch request.action {
        case .copy:
            FinderRequest.copyPaths(paths)
            finish()
        case .open:
            openTerminal(at: paths[0])
        case .parent:
            let folder = URL(fileURLWithPath: paths[0], isDirectory: true).standardizedFileURL
            if let expected = request.path,
               folder.path != URL(fileURLWithPath: expected, isDirectory: true).standardizedFileURL.path {
                finish()
                return
            }
            // 只将整数窗口编号传给脚本，不重新选择可能已切换的最前窗口。
            let navigate = """
            tell application "Finder"
                if (count of Finder windows) is 0 then return
                if (id of front Finder window) is not \(id) then return
                set targetWindow to Finder window id \(id)
                set currentFolder to target of targetWindow as alias
                if POSIX path of currentFolder is "/" then return
                set target of targetWindow to container of currentFolder
                activate
            end tell
            """
            if runFinderScript(navigate) != nil { finish() }
        }
    }

    private func runFinderScript(_ source: String) -> NSAppleEventDescriptor? {
        guard let script = NSAppleScript(source: source) else {
            showError("Could not access Finder", detail: "Could not create the Finder script.")
            return nil
        }
        var error: NSDictionary?
        let result = script.executeAndReturnError(&error)
        if let error {
            let number = error[NSAppleScript.errorNumber] as? Int
            let detail = number == -1743
                ? "Allow FinderUtil to control Finder in System Settings → Privacy & Security → Automation, then try again."
                : error[NSAppleScript.errorMessage] as? String ?? "Could not access the current Finder folder."
            showError("Could not access Finder", detail: detail)
            return nil
        }
        return result
    }

    private func showError(_ title: String, detail: String) {
        NSApp.unhide(nil)
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = title
        alert.informativeText = detail
        alert.runModal()
    }
}
