import MACleanerCore
import SwiftUI

struct LargeFileScannerView: View {
    @Environment(\.appDependencies) private var dependencies

    var body: some View {
        LargeFileScannerContent(viewModel: LargeFileScannerViewModel(dependencies: dependencies))
    }
}

private struct LargeFileScannerContent: View {
    @State var viewModel: LargeFileScannerViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            FeatureControlStrip {
                MetricCardView(title: "Large Files", value: "\(viewModel.files.count)", systemImage: "doc.text.magnifyingglass")
                MetricCardView(title: "Total Size", value: AppFormatters.bytes(viewModel.totalSize), systemImage: "internaldrive")
            } actions: {
                Stepper("Threshold: \(viewModel.thresholdMB) MB", value: $viewModel.thresholdMB, in: 1...1_000_000, step: 50)
                    .frame(width: 230)
                Button("Choose Folder") {
                    viewModel.chooseAndScan()
                }
                .keyboardShortcut("o", modifiers: [.command])
                .help("Choose a folder to scan")
                Button("Trash Selected") {
                    viewModel.prepareTrashSelected()
                }
                .disabled(viewModel.selectedFileIDs.isEmpty)
                .keyboardShortcut(.delete, modifiers: [])
                .help("Preview selected large files before moving to Trash")
                Button("Cancel") {
                    viewModel.cancel()
                }
                .disabled(!viewModel.isScanning)
                .keyboardShortcut(.cancelAction)
                .help("Cancel large file scanning")
            }

            if viewModel.isScanning {
                ScanProgressView(title: "Finding large files", progress: viewModel.progress, cancel: viewModel.cancel)
            }

            TextField("Filter files", text: $viewModel.searchText)
                .textFieldStyle(.roundedBorder)

            if viewModel.files.isEmpty && !viewModel.isScanning {
                EmptyStateView(title: "Choose a folder to scan", message: "Files larger than the threshold will appear here with preview and safe Trash actions.", systemImage: "doc.text.magnifyingglass")
            } else {
                Table(viewModel.filteredFiles, selection: $viewModel.selectedFileIDs) {
                    TableColumn("Name") { file in
                        Text(file.name)
                    }
                    TableColumn("Size") { file in
                        Text(AppFormatters.bytes(file.logicalSize))
                    }
                    TableColumn("Modified") { file in
                        Text(AppFormatters.date(file.modifiedAt))
                    }
                    TableColumn("Path") { file in
                        Text(file.url.path)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                }
                .contextMenu(forSelectionType: LargeFileCandidate.ID.self) { selection in
                    Button("Open / Preview") {
                        if let id = selection.first {
                            FileActionCenter.openItem(id)
                        }
                    }
                    .help("Open the selected file")
                    Button("Reveal in Finder") {
                        if let id = selection.first {
                            FileActionCenter.revealInFinder(id)
                        }
                    }
                    .help("Reveal the selected file in Finder")
                    Button("Preview Trash") {
                        viewModel.prepareTrashSelected()
                    }
                    .help("Preview selected files before moving to Trash")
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
