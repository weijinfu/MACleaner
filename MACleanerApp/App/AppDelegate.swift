import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        DispatchQueue.main.async {
            self.configureMainWindows()
        }
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        configureMainWindows()
    }

    private func configureMainWindows() {
        for window in NSApp.windows where window.title == "MACleaner" {
            window.titleVisibility = .hidden
            window.titlebarAppearsTransparent = true
            window.isMovableByWindowBackground = true
            window.styleMask.insert(.fullSizeContentView)
            window.toolbarStyle = .unifiedCompact
            window.backgroundColor = .clear
        }
    }
}
