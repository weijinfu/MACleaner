import MACleanerCore
import SwiftUI

struct DiskAnalyzerView: View {
    @Environment(\.appDependencies) private var dependencies

    var body: some View {
        DiskAnalyzerContent(viewModel: DiskAnalyzerViewModel(dependencies: dependencies))
    }
}

private struct DiskAnalyzerContent: View {
    @State var viewModel: DiskAnalyzerViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            FeatureControlStrip {
                MetricCardView(title: "Current", value: viewModel.currentNode?.name ?? "None", systemImage: "folder")
                MetricCardView(title: "Allocated", value: AppFormatters.bytes(viewModel.currentNode?.allocatedSize ?? 0), systemImage: "internaldrive")
                MetricCardView(title: "Files", value: "\(viewModel.currentNode?.fileCount ?? viewModel.progress.processedItemCount)", systemImage: "doc")
                MetricCardView(title: "Folders", value: "\(viewModel.currentNode?.folderCount ?? 0)", systemImage: "folder")
            } actions: {
                Button("Root") {
                    viewModel.goToRoot()
                }
                .disabled(viewModel.rootNode == nil || viewModel.navigationPath.isEmpty)
                .help("Return to the scanned root folder")
                Button("Up") {
                    viewModel.goUp()
                }
                .disabled(viewModel.navigationPath.isEmpty)
                .keyboardShortcut(.leftArrow, modifiers: [.command])
                .help("Move up one level")
                Button("Choose Folder") {
                    viewModel.chooseAndScan()
                }
                .keyboardShortcut("o", modifiers: [.command])
                .help("Choose a folder to analyze")
                Button("Cancel") {
                    viewModel.cancel()
                }
                .disabled(!viewModel.isScanning)
                .keyboardShortcut(.cancelAction)
                .help("Cancel disk analysis")
            }

            if viewModel.isScanning {
                ScanProgressView(title: "Analyzing disk usage", progress: viewModel.progress, cancel: viewModel.cancel)
            }

            TextField("Filter scanned folders", text: $viewModel.searchText)
                .textFieldStyle(.roundedBorder)

            Text(viewModel.breadcrumbTitle)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.middle)

            if viewModel.rootNode == nil && !viewModel.isScanning {
                EmptyStateView(
                    title: "Choose a folder to analyze",
                    message: "MACleaner will calculate logical size, allocated size, file count, and folder count without blocking the main thread.",
                    systemImage: "internaldrive"
                )
            } else {
                Table(viewModel.rows, selection: $viewModel.selectedNodeID) {
                    TableColumn("Name") { node in
                        HStack {
                            Label(node.name, systemImage: node.isDirectory ? "folder" : "doc")
                            Spacer()
                            if node.isDirectory {
                                Button("Open") {
                                    viewModel.selectedNodeID = node.id
                                    viewModel.openSelectedNode()
                                }
                                .buttonStyle(.borderless)
                            }
                        }
                    }
                    TableColumn("Allocated") { node in
                        Text(AppFormatters.bytes(node.allocatedSize))
                    }
                    TableColumn("Logical") { node in
                        Text(AppFormatters.bytes(node.logicalSize))
                    }
                    TableColumn("Files") { node in
                        Text("\(node.fileCount)")
                    }
                    TableColumn("Folders") { node in
                        Text("\(node.folderCount)")
                    }
                    TableColumn("Path") { node in
                        Text(node.url.path)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                }
                .contextMenu(forSelectionType: DiskUsageNode.ID.self) { selection in
                    Button("Open / Preview") {
                        if let id = selection.first {
                            FileActionCenter.openItem(id)
                        }
                    }
                    Button("Open in Analyzer") {
                        if let id = selection.first {
                            viewModel.selectedNodeID = id
                            viewModel.openSelectedNode()
                        }
                    }
                    Button("Reveal in Finder") {
                        if let id = selection.first {
                            FileActionCenter.revealInFinder(id)
                        }
                    }
                }
            }

            if !viewModel.skippedIssues.isEmpty {
                DisclosureGroup("Skipped \(viewModel.skippedIssues.count) path(s)") {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(viewModel.skippedIssues.prefix(8)) { issue in
                            Text("\(issue.url?.path(percentEncoded: false) ?? "Unknown"): \(issue.message)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .truncationMode(.middle)
                        }
                    }
                    .padding(.top, 4)
                }
            }
        }
        .onDisappear(perform: viewModel.cancel)
    }
}
