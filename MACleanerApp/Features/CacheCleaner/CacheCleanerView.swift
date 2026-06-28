import MACleanerCore
import SwiftUI

struct CacheCleanerView: View {
    @Environment(\.appDependencies) private var dependencies
    @Environment(AppState.self) private var appState

    var body: some View {
        CacheCleanerContent(
            viewModel: CacheCleanerViewModel(
                dependencies: dependencies,
                initialItems: appState.cachedCacheItems
            ) { items in
                appState.cachedCacheItems = items
                appState.dashboardSummary = HealthSummary(
                    applicationCount: appState.cachedApplications.count,
                    cacheReclaimableSize: items.reduce(0) { $0 + $1.size },
                    startupItemCount: appState.cachedStartupItems.count,
                    fullDiskAccessStatus: appState.dashboardSummary?.fullDiskAccessStatus ?? .unknown
                )
            }
        )
    }
}

private struct CacheCleanerContent: View {
    @State var viewModel: CacheCleanerViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            FeatureControlStrip {
                MetricCardView(title: "Locations", value: "\(viewModel.items.count)", systemImage: "folder.badge.gearshape")
                MetricCardView(title: "Reclaimable", value: AppFormatters.bytes(viewModel.totalReclaimable), systemImage: "sparkles")
            } actions: {
                Button(viewModel.isScanning ? "Scanning..." : "Scan Caches") {
                    viewModel.scan()
                }
                .disabled(viewModel.isScanning)
                .keyboardShortcut("r", modifiers: [.command])
                .help("Scan cache locations")
                Button("Select All") {
                    viewModel.selectAll()
                }
                .disabled(viewModel.items.isEmpty)
                .help("Select all displayed cache items")
                Button("Smart Clean Preview") {
                    viewModel.smartCleanPreview()
                }
                .disabled(viewModel.isScanning)
                .help("Scan if needed, select cache items automatically, then show a Trash preview")
                Button("Trash Selected") {
                    viewModel.prepareTrashSelected()
                }
                .disabled(viewModel.selectedItemIDs.isEmpty)
                .keyboardShortcut(.delete, modifiers: [])
                .help("Preview selected cache items before moving to Trash")
            }

            if viewModel.isScanning {
                HStack(spacing: 10) {
                    ProgressView()
                        .controlSize(.small)
                    Text("Calculating reclaimable space...")
                        .foregroundStyle(.secondary)
                }
                .padding(12)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8))
            }

            if viewModel.items.isEmpty && !viewModel.isScanning {
                EmptyStateView(
                    title: "Scan known cache locations",
                    message: "User caches, Xcode data, simulator caches, browser caches, and logs are calculated before any cleaning action is offered.",
                    systemImage: "sparkles"
                )
            } else {
                CacheCategorySelectionView(viewModel: viewModel)

                Table(viewModel.items, selection: $viewModel.selectedItemIDs) {
                    TableColumn("Location") { item in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.name)
                            Text(item.url.path)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .truncationMode(.middle)
                        }
                    }
                    TableColumn("Category") { item in
                        Text(item.category)
                    }
                    TableColumn("Size") { item in
                        Text(AppFormatters.bytes(item.size))
                    }
                    TableColumn("Access") { item in
                        Text(item.requiresFullDiskAccess ? "May require Full Disk Access" : "User accessible")
                            .foregroundStyle(item.requiresFullDiskAccess ? .secondary : .primary)
                    }
                }
                .contextMenu(forSelectionType: CacheItem.ID.self) { selection in
                    Button("Open / Preview") {
                        if let id = selection.first {
                            FileActionCenter.openItem(id)
                        }
                    }
                    .help("Open the selected cache item")
                    Button("Reveal in Finder") {
                        if let id = selection.first {
                            FileActionCenter.revealInFinder(id)
                        }
                    }
                    .help("Reveal the selected cache item in Finder")
                    Button("Preview Trash") {
                        viewModel.prepareTrashSelected()
                    }
                    .help("Preview selected cache items before moving to Trash")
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

private struct CacheCategorySelectionView: View {
    let viewModel: CacheCleanerViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Select by Category")
                    .font(.headline)
                Spacer()
                Text("\(viewModel.selectedItemIDs.count) selected")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 230), spacing: 10)], spacing: 10) {
                ForEach(viewModel.categorySummaries) { summary in
                    Button {
                        viewModel.toggleCategorySelection(summary.category)
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: selectionIcon(for: summary))
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(summary.isPartiallySelected ? .green : .secondary)
                                .frame(width: 24)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(summary.category)
                                    .font(.headline)
                                    .lineLimit(1)
                                Text("\(summary.itemCount) items - \(AppFormatters.bytes(summary.totalSize))")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }

                            Spacer()
                        }
                        .padding(10)
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .strokeBorder(summary.isPartiallySelected ? Color.green.opacity(0.42) : Color.white.opacity(0.12), lineWidth: 1)
                        }
                    }
                    .buttonStyle(PressFeedbackButtonStyle())
                    .help(summary.isFullySelected ? "Deselect \(summary.category)" : "Select \(summary.category)")
                }
            }
        }
        .glassPanel(cornerRadius: 14, padding: 14)
    }

    private func selectionIcon(for summary: CacheCategorySummary) -> String {
        if summary.isFullySelected {
            return "checkmark.circle.fill"
        } else if summary.isPartiallySelected {
            return "minus.circle.fill"
        }
        return "circle"
    }
}
