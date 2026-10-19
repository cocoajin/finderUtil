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

final class AppDelegate: NSObject, NSApplicationDelegate {
    func handleURL(_ requestURL: URL) {
        // SwiftUI 通过 onOpenURL 接收链接，避免请求只唤起设置窗口而不执行操作。
        guard requestURL.scheme == "finderutil",
              let action = requestURL.host,
              ["open", "parent"].contains(action) else {
            return
        }

        NSApp.hide(nil)

        if action == "parent" {
            goToParentFolder()
            return
        }

        guard
              let components = URLComponents(url: requestURL, resolvingAgainstBaseURL: false),
              let path = components.queryItems?.first(where: { $0.name == "path" })?.value else {
            return
        }

        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: path, isDirectory: &isDirectory),
              isDirectory.boolValue else {
            showError("Folder not found", detail: path)
            return
        }

        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        task.arguments = ["-a", "Terminal", path]
        task.terminationHandler = { process in
            DispatchQueue.main.async {
                if process.terminationStatus == 0 {
                    NSApp.terminate(nil)
                } else {
                    self.showError(
                        "Could not open Terminal",
                        detail: "The system open command returned status \(process.terminationStatus)."
                    )
                }
            }
        }

        do {
            try task.run()
        } catch {
            showError("Could not open Terminal", detail: error.localizedDescription)
        }
    }

    private func goToParentFolder() {
        // 直接导航 Finder 最前面的窗口，无需匹配字符串路径或读取扩展监控范围。
        let source = """
        tell application "Finder"
            if (count of Finder windows) is 0 then return
            set targetWindow to front Finder window
            set currentFolder to target of targetWindow as alias
            if POSIX path of currentFolder is "/" then return
            set target of targetWindow to container of currentFolder
            activate
        end tell
        """

        guard let script = NSAppleScript(source: source) else {
            showError("Could not navigate Finder", detail: "Could not create the navigation script.")
            return
        }
        var error: NSDictionary?
        script.executeAndReturnError(&error)
        if let error {
            let number = error[NSAppleScript.errorNumber] as? Int
            let detail = number == -1743
                ? "Allow FinderUtil to control Finder in System Settings → Privacy & Security → Automation, then try again."
                : error[NSAppleScript.errorMessage] as? String ?? "Could not navigate to the parent folder."
            showError("Could not navigate Finder", detail: detail)
        } else {
            NSApp.terminate(nil)
        }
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
