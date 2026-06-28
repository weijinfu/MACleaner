import Foundation
import MACleanerCore
import Observation

@MainActor
@Observable
final class CacheCleanerViewModel {
    var items: [CacheItem] = []
    var selectedItemIDs: Set<CacheItem.ID> = []
    var isScanning = false
    var pendingTrashURLs: [URL] = []
    var trashPreview: TrashPreview?
    var trashReport: TrashOperationReport?

    private let cacheScanService: any CacheScanServicing
    private let trashManager: any TrashManaging
    private let onItemsChanged: ([CacheItem]) -> Void

    init(
        dependencies: AppDependencyContainer,
        initialItems: [CacheItem] = [],
        onItemsChanged: @escaping ([CacheItem]) -> Void = { _ in }
    ) {
        self.cacheScanService = dependencies.cacheScanService
        self.trashManager = dependencies.trashManager
        self.items = initialItems
        self.onItemsChanged = onItemsChanged
    }

    var totalReclaimable: Int64 {
        items.reduce(0) { $0 + $1.size }
    }

    var selectedItems: [CacheItem] {
        items.filter { selectedItemIDs.contains($0.id) }
    }

    var categorySummaries: [CacheCategorySummary] {
        Dictionary(grouping: items, by: \.category)
            .map { category, items in
                CacheCategorySummary(
                    category: category,
                    itemCount: items.count,
                    totalSize: items.reduce(0) { $0 + $1.size },
                    isFullySelected: items.allSatisfy { selectedItemIDs.contains($0.id) },
                    isPartiallySelected: items.contains { selectedItemIDs.contains($0.id) }
                )
            }
            .sorted {
                if $0.totalSize == $1.totalSize {
                    return $0.category.localizedCaseInsensitiveCompare($1.category) == .orderedAscending
                }
                return $0.totalSize > $1.totalSize
            }
    }

    func scan() {
        isScanning = true
        Task {
            items = await cacheScanService.scanCaches()
            selectedItemIDs = []
            onItemsChanged(items)
            isScanning = false
        }
    }

    func selectAll() {
        selectedItemIDs = Set(items.map(\.id))
    }

    func toggleCategorySelection(_ category: String) {
        let categoryIDs = Set(items.filter { $0.category == category }.map(\.id))
        guard !categoryIDs.isEmpty else { return }

        if categoryIDs.isSubset(of: selectedItemIDs) {
            selectedItemIDs.subtract(categoryIDs)
        } else {
            selectedItemIDs.formUnion(categoryIDs)
        }
    }

    func smartCleanPreview() {
        Task {
            if items.isEmpty {
                isScanning = true
                items = await cacheScanService.scanCaches()
                onItemsChanged(items)
                isScanning = false
            }

            selectedItemIDs = Set(items.filter { !$0.requiresFullDiskAccess }.map(\.id))
            if selectedItemIDs.isEmpty {
                selectedItemIDs = Set(items.map(\.id))
            }
            prepareTrashSelected()
        }
    }

    func prepareTrashSelected() {
        let items = selectedItems.map {
            TrashPreviewItem(url: $0.url, name: $0.name, category: $0.category, size: $0.size)
        }
        guard !items.isEmpty else { return }
        trashPreview = TrashPreview(
            title: "Move selected cache items to Trash?",
            message: "Review cache items before continuing.",
            items: items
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

struct CacheCategorySummary: Identifiable, Hashable {
    let category: String
    let itemCount: Int
    let totalSize: Int64
    let isFullySelected: Bool
    let isPartiallySelected: Bool

    var id: String { category }
}
