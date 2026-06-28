import MACleanerCore
import SwiftUI

struct StartupItemsView: View {
    @Environment(\.appDependencies) private var dependencies
    @Environment(AppState.self) private var appState

    var body: some View {
        StartupItemsContent(
            viewModel: StartupItemsViewModel(
                dependencies: dependencies,
                initialItems: appState.cachedStartupItems
            ) { items in
                appState.cachedStartupItems = items
                appState.dashboardSummary = HealthSummary(
                    applicationCount: appState.cachedApplications.count,
                    cacheReclaimableSize: appState.cachedCacheItems.reduce(0) { $0 + $1.size },
                    startupItemCount: items.count,
                    fullDiskAccessStatus: appState.dashboardSummary?.fullDiskAccessStatus ?? .unknown
                )
            }
        )
    }
}

private struct StartupItemsContent: View {
    @State var viewModel: StartupItemsViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            FeatureControlStrip {
                MetricCardView(title: "Startup Items", value: "\(viewModel.items.count)", systemImage: "power")
                MetricCardView(title: "Selected", value: "\(viewModel.selectedItemIDs.count)", systemImage: "checkmark.circle")
            } actions: {
                Button(viewModel.isScanning ? "Scanning..." : "Scan Startup Items") {
                    viewModel.scan()
                }
                .disabled(viewModel.isScanning)
                .keyboardShortcut("r", modifiers: [.command])
                .help("Scan startup item plist files")
                Button("Trash Selected Plists") {
                    viewModel.prepareTrashSelected()
                }
                .disabled(viewModel.selectedItemIDs.isEmpty)
                .keyboardShortcut(.delete, modifiers: [])
                .help("Preview selected startup plist files before moving to Trash")
            }

            Text("Startup items are LaunchAgent and LaunchDaemon plist files. Review them carefully before moving selected plist files to Trash.")
                .font(.caption)
                .foregroundStyle(.secondary)

            if viewModel.items.isEmpty && !viewModel.isScanning {
                EmptyStateView(title: "Scan startup items", message: "MACleaner will inspect user and system LaunchAgents and LaunchDaemons.", systemImage: "power")
            } else {
                Table(viewModel.items, selection: $viewModel.selectedItemIDs) {
                    TableColumn("Label") { item in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.label)
                            Text(item.url.path)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .truncationMode(.middle)
                        }
                    }
                    TableColumn("Kind") { item in
                        Text(item.kind.rawValue)
                    }
                    TableColumn("Scope") { item in
                        Text(item.isUserScoped ? "User" : "System")
                    }
                    TableColumn("Run At Load") { item in
                        Text(item.runAtLoad ? "Yes" : "No")
                    }
                    TableColumn("Keep Alive") { item in
                        Text(item.keepAlive ? "Yes" : "No")
                    }
                    TableColumn("Command") { item in
                        Text(item.command)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                }
                .contextMenu(forSelectionType: StartupItem.ID.self) { selection in
                    Button("Open / Preview") {
                        if let id = selection.first {
                            FileActionCenter.openItem(id)
                        }
                    }
                    .help("Open the selected plist file")
                    Button("Reveal in Finder") {
                        if let id = selection.first {
                            FileActionCenter.revealInFinder(id)
                        }
                    }
                    .help("Reveal the selected plist file in Finder")
                    Button("Preview Trash") {
                        viewModel.prepareTrashSelected()
                    }
                    .help("Preview selected startup plist files before moving to Trash")
                }
            }
        }
        .sheet(item: $viewModel.trashPreview) { preview in
            TrashPreviewSheet(preview: preview) {
                viewModel.trashPreview = nil
            } confirm: { selectedItems in
                viewModel.confirmTrash(selectedItems)
            }
        }
        .sheet(item: $viewModel.trashReport) { report in
            TrashOperationReportSheet(report: report) {
                viewModel.trashReport = nil
            }
        }
    }
}
