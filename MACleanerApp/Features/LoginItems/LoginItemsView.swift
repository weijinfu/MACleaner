import MACleanerCore
import SwiftUI

struct LoginItemsView: View {
    @Environment(\.appDependencies) private var dependencies
    @Environment(AppState.self) private var appState

    var body: some View {
        LoginItemsContent(
            viewModel: LoginItemsViewModel(
                dependencies: dependencies,
                initialItems: appState.cachedLoginItems
            ) { items in
                appState.cachedLoginItems = items
            }
        )
    }
}

private struct LoginItemsContent: View {
    @State var viewModel: LoginItemsViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            FeatureControlStrip {
                MetricCardView(title: "Readable Items", value: "\(viewModel.items.count)", systemImage: "person.crop.circle.badge.checkmark")
                MetricCardView(title: "Selected", value: "\(viewModel.selectedItemIDs.count)", systemImage: "checkmark.circle")
            } actions: {
                Button(viewModel.isScanning ? "Scanning..." : "Scan Login Items") {
                    viewModel.scan()
                }
                .disabled(viewModel.isScanning)
                .keyboardShortcut("r", modifiers: [.command])
                .help("Scan readable login item files")
                Button("Open System Settings") {
                    PermissionSettingsOpener.openLoginItemsSettings()
                }
                .help("Open macOS Login Items settings")
                Button("Trash Selected Files") {
                    viewModel.prepareTrashSelected()
                }
                .disabled(viewModel.selectedItemIDs.isEmpty)
                .keyboardShortcut(.delete, modifiers: [])
                .help("Preview selected login item files before moving to Trash")
            }

            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "info.circle")
                    .foregroundStyle(.secondary)
                Text("macOS manages many Login Items in protected system databases. MACleaner shows readable user-owned plist/background item files here and opens System Settings for Apple-managed entries.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(12)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8))

            if viewModel.items.isEmpty && !viewModel.isScanning {
                EmptyStateView(title: "Scan login items", message: "Readable user login/background item files will appear here. Use System Settings for protected entries.", systemImage: "person.crop.circle.badge.checkmark")
            } else {
                Table(viewModel.items, selection: $viewModel.selectedItemIDs) {
                    TableColumn("Name") { item in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.name)
                            Text(item.url.path)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .truncationMode(.middle)
                        }
                    }
                    TableColumn("Source") { item in
                        Text(item.source.rawValue)
                    }
                    TableColumn("Scope") { item in
                        Text(item.isUserScoped ? "User" : "System")
                    }
                    TableColumn("Command") { item in
                        Text(item.command)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                }
                .contextMenu(forSelectionType: LoginItem.ID.self) { selection in
                    Button("Open / Preview") {
                        if let id = selection.first {
                            FileActionCenter.openItem(id)
                        }
                    }
                    .help("Open the selected login item file")
                    Button("Reveal in Finder") {
                        if let id = selection.first {
                            FileActionCenter.revealInFinder(id)
                        }
                    }
                    .help("Reveal the selected login item file in Finder")
                    Button("Preview Trash") {
                        viewModel.prepareTrashSelected()
                    }
                    .help("Preview selected login item files before moving to Trash")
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
