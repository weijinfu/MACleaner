import SwiftUI

struct MACleanerCommands: Commands {
    var body: some Commands {
        CommandMenu("Safety") {
            Button("Open Full Disk Access Settings") {
                PermissionSettingsOpener.openFullDiskAccessSettings()
            }
            .keyboardShortcut(",", modifiers: [.command, .option])

            Button("Open Login Items Settings") {
                PermissionSettingsOpener.openLoginItemsSettings()
            }
        }
    }
}
