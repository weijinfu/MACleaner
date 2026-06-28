import AppKit
import MACleanerCore

enum PermissionSettingsOpener {
    static func openFullDiskAccessSettings() {
        guard let url = FullDiskAccessGuidance.standard.settingsURL else {
            return
        }
        NSWorkspace.shared.open(url)
    }

    static func openLoginItemsSettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.LoginItems-Settings.extension") else {
            return
        }
        NSWorkspace.shared.open(url)
    }
}
