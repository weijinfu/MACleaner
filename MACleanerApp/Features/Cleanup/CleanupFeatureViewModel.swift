import Foundation
import MACleanerCore
import Observation

enum CleanupFeatureKind {
    case developer
    case packageManager
}

@MainActor
@Observable
final class CleanupFeatureViewModel {
    var items: [CleanupItem] = []
    var selectedItemIDs: Set<CleanupItem.ID> = []
    var isScanning = false
    var pendingTrashURLs: [URL] = []
    var trashPreview: TrashPreview?
    var trashReport: TrashOperationReport?

    let kind: CleanupFeatureKind
    private let scanService: any CleanupScanServicing
    private let trashManager: any TrashManaging

    init(kind: CleanupFeatureKind, dependencies: AppDependencyContainer) {
        self.kind = kind
        self.scanService = kind == .developer
            ? dependencies.developerCleanupScanService
            : dependencies.packageCleanupScanService
        self.trashManager = dependencies.trashManager
    }

    var title: String {
        kind == .developer ? "Developer Cleanup" : "Package Cleanup"
    }

    var emptyMessage: String {
        kind == .developer
            ? "Scan Xcode, Simulator, SwiftPM, and developer tool artifacts before selecting anything to move to Trash."
            : "Scan package manager caches and stores before selecting anything to move to Trash."
    }

    var totalSize: Int64 {
        items.reduce(0) { $0 + $1.size }
    }

    var selectedItems: [CleanupItem] {
        items.filter { selectedItemIDs.contains($0.id) }
    }

    func scan() {
        isScanning = true
        Task {
            items = await scanService.scanCleanupItems()
            selectedItemIDs = []
            isScanning = false
        }
    }

    func selectAll() {
        selectedItemIDs = Set(items.map(\.id))
    }

    func prepareTrashSelected() {
        trashPreview = TrashPreview(
            title: "Move selected cleanup items to Trash?",
            message: "Review selected artifacts before continuing.",
            items: selectedItems.map {
                TrashPreviewItem(url: $0.url, name: $0.name, category: $0.category, size: $0.size)
            }
        )
    }

    func confirmTrash(_ selectedPreviewItems: [TrashPreviewItem]? = nil) {
        let urls = selectedPreviewItems?.map(\.url) ?? trashPreview?.urls ?? pendingTrashURLs
        trashPreview = nil
        pendingTrashURLs = []
        Task {
            let results = await trashManager.trash(urls)
            let succeededURLs = Set(results.filter(\.succeeded).map(\.originalURL))
            items.removeAll { succeededURLs.contains($0.url) }
            selectedItemIDs = []
            trashReport = TrashOperationReport(results: results)
        }
    }
}
