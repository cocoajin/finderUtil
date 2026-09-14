import SwiftUI

@main
struct FinderUtilApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .windowResizability(.contentSize)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func application(_ application: NSApplication, open urls: [URL]) {
        guard let requestURL = urls.first,
              requestURL.scheme == "finderutil",
              requestURL.host == "open",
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

        NSApp.hide(nil)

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
