import MACleanerCore
import SwiftUI

struct CleanupFeatureView: View {
    let kind: CleanupFeatureKind
    @Environment(\.appDependencies) private var dependencies

    var body: some View {
        CleanupFeatureContent(viewModel: CleanupFeatureViewModel(kind: kind, dependencies: dependencies))
    }
}

private struct CleanupFeatureContent: View {
    @State var viewModel: CleanupFeatureViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            FeatureControlStrip {
                MetricCardView(title: "Items", value: "\(viewModel.items.count)", systemImage: "folder.badge.gearshape")
                MetricCardView(title: "Reclaimable", value: AppFormatters.bytes(viewModel.totalSize), systemImage: "internaldrive")
            } actions: {
                Button(viewModel.isScanning ? "Scanning..." : "Scan") {
                    viewModel.scan()
                }
                .disabled(viewModel.isScanning)
                .keyboardShortcut("r", modifiers: [.command])
                .help("Scan cleanup candidates")
                Button("Select All") {
                    viewModel.selectAll()
                }
                .disabled(viewModel.items.isEmpty)
                .help("Select all displayed cleanup candidates")
                Button("Trash Selected") {
                    viewModel.prepareTrashSelected()
                }
                .disabled(viewModel.selectedItemIDs.isEmpty)
                .keyboardShortcut(.delete, modifiers: [])
                .help("Preview selected cleanup candidates before moving to Trash")
            }

            if viewModel.isScanning {
                HStack(spacing: 10) {
                    ProgressView()
                        .controlSize(.small)
                    Text("Calculating cleanup candidates...")
                        .foregroundStyle(.secondary)
                }
                .padding(12)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8))
            }

            if viewModel.items.isEmpty && !viewModel.isScanning {
                EmptyStateView(title: viewModel.title, message: viewModel.emptyMessage, systemImage: viewModel.kind == .developer ? "hammer" : "shippingbox")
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
                    TableColumn("Category", value: \.category)
                    TableColumn("Size") { item in
                        Text(AppFormatters.bytes(item.size))
                    }
                }
                .contextMenu(forSelectionType: CleanupItem.ID.self) { selection in
                    Button("Open / Preview") {
                        if let id = selection.first {
                            FileActionCenter.openItem(id)
                        }
                    }
                    .help("Open the selected cleanup candidate")
                    Button("Reveal in Finder") {
                        if let id = selection.first {
                            FileActionCenter.revealInFinder(id)
                        }
                    }
                    .help("Reveal the selected cleanup candidate in Finder")
                    Button("Preview Trash") {
                        viewModel.prepareTrashSelected()
                    }
                    .help("Preview selected cleanup candidates before moving to Trash")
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
