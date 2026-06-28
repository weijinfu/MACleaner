import Foundation
import MACleanerCore
import Observation

@MainActor
@Observable
final class LoginItemsViewModel {
    var items: [LoginItem] = []
    var selectedItemIDs: Set<LoginItem.ID> = []
    var isScanning = false
    var pendingTrashURLs: [URL] = []
    var trashPreview: TrashPreview?
    var trashReport: TrashOperationReport?

    private let loginItemService: any LoginItemServicing
    private let trashManager: any TrashManaging
    private let onItemsChanged: ([LoginItem]) -> Void

    init(
        dependencies: AppDependencyContainer,
        initialItems: [LoginItem] = [],
        onItemsChanged: @escaping ([LoginItem]) -> Void = { _ in }
    ) {
        self.loginItemService = dependencies.loginItemService
        self.trashManager = dependencies.trashManager
        self.items = initialItems
        self.onItemsChanged = onItemsChanged
    }

    var selectedItems: [LoginItem] {
        items.filter { selectedItemIDs.contains($0.id) }
    }

    func scan() {
        isScanning = true
        Task {
            items = await loginItemService.scanLoginItems()
            selectedItemIDs = []
            onItemsChanged(items)
            isScanning = false
        }
    }

    func prepareTrashSelected() {
        trashPreview = TrashPreview(
            title: "Move selected login item files to Trash?",
            message: "Review login item files carefully; removing them can change startup behavior.",
            items: selectedItems.map {
                TrashPreviewItem(url: $0.url, name: $0.name, category: $0.source.rawValue, size: nil)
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
