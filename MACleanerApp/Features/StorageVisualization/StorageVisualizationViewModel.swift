import Foundation
import MACleanerCore
import Observation

@MainActor
@Observable
final class StorageVisualizationViewModel {
    var selectedRootURL: URL?
    var rootNode: DiskUsageNode?
    var progress = ScanProgressSnapshot()
    var isScanning = false

    private let diskScanService: any DiskScanServicing
    private var scanTask: Task<Void, Never>?

    init(dependencies: AppDependencyContainer) {
        self.diskScanService = dependencies.diskScanService
    }

    func chooseAndScan() {
        guard let url = FileActionCenter.chooseDirectory() else { return }
        scan(url)
    }

    func scan(_ url: URL) {
        scanTask?.cancel()
        selectedRootURL = url
        rootNode = nil
        progress = ScanProgressSnapshot(currentURL: url)
        isScanning = true

        scanTask = Task {
            do {
                for try await event in diskScanService.scan(rootURL: url) {
                    switch event {
                    case .progress(let snapshot):
                        progress = snapshot
                    case .completed(let node):
                        rootNode = node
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
}
