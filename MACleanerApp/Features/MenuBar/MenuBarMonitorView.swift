import MACleanerCore
import SwiftUI

struct MenuBarMonitorView: View {
    @Bindable var appState: AppState
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                MenuBarBroomIcon(size: 22)
                Text("MACleaner")
            }
                .font(.headline)

            Divider()

            if let summary = appState.menuBarSummary {
                MenuBarMetricRow(title: "Cache", value: AppFormatters.bytes(summary.cacheReclaimableSize))
                MenuBarMetricRow(title: "Apps", value: "\(summary.applicationCount)")
                MenuBarMetricRow(title: "Startup", value: "\(summary.startupItemCount)")
                MenuBarMetricRow(title: "FDA", value: fullDiskAccessText(summary.fullDiskAccessStatus))
            } else {
                Text("No summary loaded")
                    .foregroundStyle(.secondary)
            }

            Divider()

            Button(appState.isRefreshingMenuBarSummary ? "Refreshing..." : "Refresh Summary") {
                appState.refreshMenuBarSummary()
            }
            .disabled(appState.isRefreshingMenuBarSummary)
            .help("Refresh menu bar summary")

            Button("Open MACleaner") {
                openWindow(id: "main")
                NSApp.activate(ignoringOtherApps: true)
            }
            .help("Open the main MACleaner window")

            Button("Full Disk Access Settings") {
                PermissionSettingsOpener.openFullDiskAccessSettings()
            }
            .help("Open Full Disk Access settings")

            Button("Quit MACleaner") {
                NSApp.terminate(nil)
            }
            .keyboardShortcut("q")
        }
        .padding(12)
        .frame(width: 240)
        .task {
            if appState.menuBarSummary == nil {
                appState.refreshMenuBarSummary()
            }
        }
    }

    private func fullDiskAccessText(_ status: FullDiskAccessStatus) -> String {
        switch status {
        case .likelyAvailable:
            "Available"
        case .likelyLimited:
            "Limited"
        case .unknown:
            "Unknown"
        }
    }
}

private struct MenuBarMetricRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.system(.body, design: .rounded).weight(.medium))
        }
    }
}
