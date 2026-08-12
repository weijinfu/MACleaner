import MACleanerCore
import SwiftUI

struct ApplicationUninstallerView: View {
    @Environment(\.appDependencies) private var dependencies
    @Environment(AppState.self) private var appState

    var body: some View {
        ApplicationUninstallerContent(
            viewModel: ApplicationUninstallerViewModel(
                dependencies: dependencies,
                initialApplications: appState.cachedApplications
            ) { applications in
                appState.cachedApplications = applications
                appState.dashboardSummary = HealthSummary(
                    applicationCount: applications.count,
                    cacheReclaimableSize: appState.cachedCacheItems.reduce(0) { $0 + $1.size },
                    startupItemCount: appState.cachedStartupItems.count,
                    fullDiskAccessStatus: appState.dashboardSummary?.fullDiskAccessStatus ?? .unknown
                )
            }
        )
    }
}

private struct ApplicationUninstallerContent: View {
    @State var viewModel: ApplicationUninstallerViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            FeatureControlStrip {
                MetricCardView(title: "Applications", value: "\(viewModel.applications.count)", systemImage: "app.badge")
                MetricCardView(title: "Install Size", value: AppFormatters.bytes(viewModel.totalApplicationSize), systemImage: "internaldrive")
                MetricCardView(title: "Related Files", value: "\(viewModel.relatedFiles.count)", systemImage: "folder.badge.gearshape")
            } actions: {
                Button(viewModel.isScanning ? "Scanning..." : "Scan Applications") {
                    viewModel.scan()
                }
                .disabled(viewModel.isScanning)
                .keyboardShortcut("r", modifiers: [.command])
                .help("Scan installed applications")
                Button("Cancel") {
                    viewModel.cancel()
                }
                .disabled(!viewModel.isScanning && !viewModel.isLoadingRelatedFiles)
                .keyboardShortcut(.cancelAction)
                .help("Cancel application scanning")
            }

            HStack(alignment: .top, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    TextField("Search apps", text: $viewModel.searchText)
                        .textFieldStyle(.roundedBorder)

                    Table(viewModel.filteredApplications, selection: $viewModel.selectedApplicationID) {
                        TableColumn("App") { app in
                            HStack(spacing: 8) {
                                Image(nsImage: NSWorkspace.shared.icon(forFile: app.url.path))
                                    .resizable()
                                    .frame(width: 22, height: 22)
                                Text(app.name)
                                    .lineLimit(1)
                            }
                        }
                        TableColumn("Bundle ID", value: \.bundleIdentifier)
                        TableColumn("Version", value: \.version)
                        TableColumn("Size") { app in
                            Text(AppFormatters.bytes(app.installSize))
                        }
                        TableColumn("Last Opened") { app in
                            Text(AppFormatters.date(app.lastOpened))
                        }
                    }
                    .contextMenu(forSelectionType: ApplicationRecord.ID.self) { selection in
                        Button("Open App") {
                            if let id = selection.first {
                                FileActionCenter.openItem(id)
                            }
                        }
                        .help("Open the selected application")
                        Button("Reveal in Finder") {
                            if let id = selection.first {
                                FileActionCenter.revealInFinder(id)
                            }
                        }
                        .help("Reveal the selected application in Finder")
                        Button("Preview Trash") {
                            viewModel.prepareTrashSelectedApplication()
                        }
                        .help("Preview app and related files before moving to Trash")
                    }
                    .onChange(of: viewModel.selectedApplicationID) {
                        viewModel.loadRelatedFilesForSelection()
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Related Files")
                            .font(.headline)
                        Spacer()
                        if viewModel.isLoadingRelatedFiles {
                            ProgressView()
                                .controlSize(.small)
                        }
                        Button("Trash Selected") {
                            viewModel.prepareTrashSelectedRelatedFiles()
                        }
                        .disabled(viewModel.selectedRelatedFileIDs.isEmpty)
                        .keyboardShortcut(.delete, modifiers: [])
                        .help("Preview selected related files before moving to Trash")
                    }

                    Table(viewModel.relatedFiles, selection: $viewModel.selectedRelatedFileIDs) {
                        TableColumn("Name") { file in
                            Text(file.url.lastPathComponent)
                                .lineLimit(1)
                        }
                        TableColumn("Category", value: \.category)
                        TableColumn("Size") { file in
                            Text(AppFormatters.bytes(file.size))
                        }
                    }
                    .contextMenu(forSelectionType: RelatedApplicationFile.ID.self) { selection in
                        Button("Open / Preview") {
                            if let id = selection.first {
                                FileActionCenter.openItem(id)
                            }
                        }
                        .help("Open the selected related file")
                        Button("Reveal in Finder") {
                            if let id = selection.first {
                                FileActionCenter.revealInFinder(id)
                            }
                        }
                        .help("Reveal the selected related file in Finder")
                        Button("Preview Trash") {
                            viewModel.prepareTrashSelectedRelatedFiles()
                        }
                        .help("Preview selected related files before moving to Trash")
                    }
                }
                .frame(minWidth: 360)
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
