import MACleanerCore
import SwiftUI

struct DuplicateFinderView: View {
    @Environment(\.appDependencies) private var dependencies

    var body: some View {
        DuplicateFinderContent(viewModel: DuplicateFinderViewModel(dependencies: dependencies))
    }
}

private struct DuplicateFinderContent: View {
    @State var viewModel: DuplicateFinderViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            FeatureControlStrip {
                MetricCardView(title: "Groups", value: "\(viewModel.groups.count)", systemImage: "doc.on.doc")
                MetricCardView(title: "Files", value: "\(viewModel.rows.count)", systemImage: "doc")
                MetricCardView(title: "Reclaimable", value: AppFormatters.bytes(viewModel.reclaimableSize), systemImage: "internaldrive")
            } actions: {
                Button("Choose Folder") {
                    viewModel.chooseAndScan()
                }
                .keyboardShortcut("o", modifiers: [.command])
                .help("Choose a folder to scan")
                Button("Select Duplicates") {
                    viewModel.selectSuggestedDuplicates()
                }
                .disabled(viewModel.groups.isEmpty)
                .help("Select all but the first file in each duplicate group")
                Button("Trash Selected") {
                    viewModel.prepareTrashSelected()
                }
                .disabled(viewModel.selectedFileIDs.isEmpty)
                .keyboardShortcut(.delete, modifiers: [])
                .help("Preview selected duplicates before moving to Trash")
                Button("Cancel") {
                    viewModel.cancel()
                }
                .disabled(!viewModel.isScanning)
                .keyboardShortcut(.cancelAction)
                .help("Cancel duplicate scanning")
            }

            if viewModel.isScanning {
                ScanProgressView(title: "Detecting duplicates", progress: viewModel.progress, cancel: viewModel.cancel)
            }

            if let safetyMessage = viewModel.safetyMessage {
                HStack(spacing: 10) {
                    Image(systemName: "checkmark.shield")
                        .foregroundStyle(.secondary)
                    Text(safetyMessage)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                .padding(10)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8))
            }

            if viewModel.groups.isEmpty && !viewModel.isScanning {
                EmptyStateView(
                    title: "Choose a folder to find duplicates",
                    message: "MACleaner groups by file size first, then hashes only candidates, then confirms matches byte by byte.",
                    systemImage: "doc.on.doc"
                )
            } else {
                Table(viewModel.rows, selection: $viewModel.selectedFileIDs) {
                    TableColumn("Name") { row in
                        HStack {
                            Text(row.name)
                            if row.isSuggestedKeep {
                                Text("Keep")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    TableColumn("Size") { row in
                        Text(AppFormatters.bytes(row.size))
                    }
                    TableColumn("Hash") { row in
                        Text(row.hash)
                            .font(.system(.caption, design: .monospaced))
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                    TableColumn("Path") { row in
                        Text(row.url.path)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                }
                .contextMenu(forSelectionType: DuplicateDisplayRow.ID.self) { selection in
                    Button("Open / Preview") {
                        if let id = selection.first {
                            FileActionCenter.openItem(id)
                        }
                    }
                    Button("Reveal in Finder") {
                        if let id = selection.first {
                            FileActionCenter.revealInFinder(id)
                        }
                    }
                    Button("Preview Trash") {
                        viewModel.prepareTrashSelected()
                    }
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
        .onDisappear(perform: viewModel.cancel)
    }
}
