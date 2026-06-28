import Foundation
import MACleanerCore
import Observation

@MainActor
@Observable
final class LargeFileScannerViewModel {
    var files: [LargeFileCandidate] = []
    var selectedFileIDs: Set<LargeFileCandidate.ID> = []
    var selectedRootURL: URL?
    var thresholdMB = 100
    var progress = ScanProgressSnapshot()
    var isScanning = false
    var searchText = ""
    var pendingTrashURLs: [URL] = []
    var trashPreview: TrashPreview?
    var trashReport: TrashOperationReport?

    private let scanService: any LargeFileScanServicing
    private let trashManager: any TrashManaging
    private var scanTask: Task<Void, Never>?

    init(dependencies: AppDependencyContainer) {
        self.scanService = dependencies.largeFileScanService
        self.trashManager = dependencies.trashManager
    }

    var filteredFiles: [LargeFileCandidate] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let sorted = files.sorted { $0.logicalSize > $1.logicalSize }
        guard !query.isEmpty else { return sorted }
        return sorted.filter {
            $0.name.localizedCaseInsensitiveContains(query)
                || $0.url.path.localizedCaseInsensitiveContains(query)
        }
    }

    var totalSize: Int64 {
        files.reduce(0) { $0 + $1.logicalSize }
    }

    var selectedFiles: [LargeFileCandidate] {
        files.filter { selectedFileIDs.contains($0.id) }
    }

    func chooseAndScan() {
        guard let url = FileActionCenter.chooseDirectory() else { return }
        scan(url)
    }

    func scan(_ url: URL) {
        scanTask?.cancel()
        files = []
        selectedFileIDs = []
        selectedRootURL = url
        progress = ScanProgressSnapshot(currentURL: url)
        isScanning = true

        let minimumSize = Int64(thresholdMB) * 1_024 * 1_024
        scanTask = Task {
            do {
                for try await event in scanService.scan(rootURL: url, minimumSize: minimumSize) {
                    switch event {
                    case .file(let file):
                        files.append(file)
                    case .progress(let snapshot):
                        progress = snapshot
                    case .skipped:
                        break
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

    func prepareTrashSelected() {
        trashPreview = TrashPreview(
            title: "Move selected large files to Trash?",
            message: "Review large files before continuing.",
            items: selectedFiles.map {
                TrashPreviewItem(url: $0.url, name: $0.name, category: "Large File", size: $0.logicalSize)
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
            files.removeAll { succeededURLs.contains($0.url) }
            selectedFileIDs = []
            trashReport = TrashOperationReport(results: results)
        }
    }
}
