import Foundation
import MACleanerCore
import Observation

struct DuplicateDisplayRow: Identifiable, Hashable {
    let id: URL
    let groupID: String
    let url: URL
    let name: String
    let size: Int64
    let hash: String
    let isSuggestedKeep: Bool
}

@MainActor
@Observable
final class DuplicateFinderViewModel {
    var groups: [DuplicateGroup] = []
    var selectedFileIDs: Set<DuplicateDisplayRow.ID> = []
    var selectedRootURL: URL?
    var progress = ScanProgressSnapshot()
    var isScanning = false
    var pendingTrashURLs: [URL] = []
    var trashPreview: TrashPreview?
    var trashReport: TrashOperationReport?
    var safetyMessage: String?

    private let detectionService: any DuplicateDetectionServicing
    private let trashManager: any TrashManaging
    private var scanTask: Task<Void, Never>?

    init(dependencies: AppDependencyContainer) {
        self.detectionService = dependencies.duplicateDetectionService
        self.trashManager = dependencies.trashManager
    }

    var rows: [DuplicateDisplayRow] {
        groups.flatMap { group in
            group.files.enumerated().map { index, file in
                DuplicateDisplayRow(
                    id: file.url,
                    groupID: group.id,
                    url: file.url,
                    name: file.name,
                    size: file.size,
                    hash: file.hash,
                    isSuggestedKeep: index == 0
                )
            }
        }
    }

    var reclaimableSize: Int64 {
        groups.reduce(0) { $0 + $1.reclaimableSize }
    }

    func chooseAndScan() {
        guard let url = FileActionCenter.chooseDirectory() else { return }
        scan(url)
    }

    func scan(_ url: URL) {
        scanTask?.cancel()
        groups = []
        selectedFileIDs = []
        selectedRootURL = url
        progress = ScanProgressSnapshot(currentURL: url)
        isScanning = true

        scanTask = Task {
            do {
                for try await event in detectionService.findDuplicates(rootURL: url) {
                    switch event {
                    case .progress(let snapshot):
                        progress = snapshot
                    case .group(let group):
                        groups.append(group)
                    case .skipped(let issue):
                        progress.skippedIssues.append(issue)
                    }
                }
            } catch {
                progress.skippedIssues.append(ScanIssue(url: url, severity: .error, message: error.localizedDescription))
            }
            isScanning = false
        }
    }

    func cancel() {
        scanTask?.cancel()
        isScanning = false
    }

    func selectSuggestedDuplicates() {
        selectedFileIDs = Set(rows.filter { !$0.isSuggestedKeep }.map(\.id))
        safetyMessage = "Selected all but the first file in each duplicate group."
    }

    func prepareTrashSelected() {
        var safeSelection = Set<DuplicateDisplayRow.ID>()
        var adjustedGroupCount = 0

        for group in groups {
            let groupIDs = group.files.map(\.url)
            let selectedInGroup = groupIDs.filter { selectedFileIDs.contains($0) }
            if selectedInGroup.count >= groupIDs.count {
                safeSelection.formUnion(selectedInGroup.dropFirst())
                adjustedGroupCount += 1
            } else {
                safeSelection.formUnion(selectedInGroup)
            }
        }

        selectedFileIDs = safeSelection
        let selectedRows = rows.filter { safeSelection.contains($0.id) }
        trashPreview = TrashPreview(
            title: "Move selected duplicates to Trash?",
            message: "MACleaner keeps at least one file in each duplicate group.",
            items: selectedRows.map {
                TrashPreviewItem(url: $0.url, name: $0.name, category: "Duplicate", size: $0.size)
            }
        )
        safetyMessage = adjustedGroupCount > 0
            ? "Selection adjusted to keep at least one file in every duplicate group."
            : nil
    }

    func confirmTrash(_ selectedPreviewItems: [TrashPreviewItem]? = nil) {
        let urls = selectedPreviewItems?.map(\.url) ?? trashPreview?.urls ?? pendingTrashURLs
        trashPreview = nil
        pendingTrashURLs = []
        Task {
            let results = await trashManager.trash(urls)
            let succeededURLs = Set(results.filter(\.succeeded).map(\.originalURL))
            groups = groups.compactMap { group in
                let remaining = group.files.filter { !succeededURLs.contains($0.url) }
                return remaining.count > 1 ? DuplicateGroup(size: group.size, files: remaining) : nil
            }
            selectedFileIDs = []
            safetyMessage = nil
            trashReport = TrashOperationReport(results: results)
        }
    }
}
