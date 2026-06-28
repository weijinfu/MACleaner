import Foundation
import MACleanerCore
import Observation

@MainActor
@Observable
final class StartupItemsViewModel {
    var items: [StartupItem] = []
    var selectedItemIDs: Set<StartupItem.ID> = []
    var isScanning = false
    var pendingTrashURLs: [URL] = []
    var trashPreview: TrashPreview?
    var trashReport: TrashOperationReport?

    private let startupItemService: any StartupItemServicing
    private let trashManager: any TrashManaging
    private let onItemsChanged: ([StartupItem]) -> Void

    init(
        dependencies: AppDependencyContainer,
        initialItems: [StartupItem] = [],
        onItemsChanged: @escaping ([StartupItem]) -> Void = { _ in }
    ) {
        self.startupItemService = dependencies.startupItemService
        self.trashManager = dependencies.trashManager
        self.items = initialItems
        self.onItemsChanged = onItemsChanged
    }

    var selectedItems: [StartupItem] {
        items.filter { selectedItemIDs.contains($0.id) }
    }

    func scan() {
        isScanning = true
        Task {
            items = await startupItemService.scanStartupItems()
            selectedItemIDs = []
            onItemsChanged(items)
            isScanning = false
        }
    }

    func prepareTrashSelected() {
        trashPreview = TrashPreview(
            title: "Move selected startup plist files to Trash?",
            message: "Review startup items carefully; removing them can change launch behavior.",
            items: selectedItems.map {
                TrashPreviewItem(url: $0.url, name: $0.label, category: $0.kind.rawValue, size: nil)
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
            onItemsChanged(items)
            trashReport = TrashOperationReport(results: results)
        }
    }
}
