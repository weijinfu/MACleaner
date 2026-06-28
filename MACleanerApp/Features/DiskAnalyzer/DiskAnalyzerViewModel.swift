import Foundation
import MACleanerCore
import Observation

@MainActor
@Observable
final class DiskAnalyzerViewModel {
    var selectedRootURL: URL?
    var rootNode: DiskUsageNode?
    var navigationPath: [DiskUsageNode] = []
    var selectedNodeID: DiskUsageNode.ID?
    var progress = ScanProgressSnapshot()
    var isScanning = false
    var searchText = ""
    var errorMessage: String?

    private let diskScanService: any DiskScanServicing
    private var scanTask: Task<Void, Never>?

    init(dependencies: AppDependencyContainer) {
        self.diskScanService = dependencies.diskScanService
    }

    var rows: [DiskUsageNode] {
        let nodes = currentNode?.children ?? []
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return nodes }
        return nodes.filter {
            $0.name.localizedCaseInsensitiveContains(query)
                || $0.url.path.localizedCaseInsensitiveContains(query)
        }
    }

    var currentNode: DiskUsageNode? {
        navigationPath.last ?? rootNode
    }

    var breadcrumbTitle: String {
        currentNode?.url.path(percentEncoded: false) ?? selectedRootURL?.path(percentEncoded: false) ?? "No folder selected"
    }

    var skippedIssues: [ScanIssue] {
        progress.skippedIssues
    }

    func chooseAndScan() {
        guard let url = FileActionCenter.chooseDirectory() else { return }
        scan(url)
    }

    func scan(_ url: URL) {
        scanTask?.cancel()
        selectedRootURL = url
        rootNode = nil
        navigationPath = []
        selectedNodeID = nil
        progress = ScanProgressSnapshot(currentURL: url)
        errorMessage = nil
        isScanning = true

        scanTask = Task {
            do {
                for try await event in diskScanService.scan(rootURL: url) {
                    switch event {
                    case .progress(let snapshot):
                        progress = snapshot
                    case .completed(let node):
                        rootNode = node
                        progress.currentURL = node.url
                    }
                }
            } catch {
                errorMessage = error.localizedDescription
            }
            isScanning = false
        }
    }

    func cancel() {
        scanTask?.cancel()
        isScanning = false
    }

    func openSelectedNode() {
        guard let selectedNodeID,
              let node = rows.first(where: { $0.id == selectedNodeID }),
              node.isDirectory else {
            return
        }
        navigationPath.append(node)
        self.selectedNodeID = nil
        searchText = ""
    }

    func goUp() {
        guard !navigationPath.isEmpty else { return }
        navigationPath.removeLast()
        selectedNodeID = nil
    }

    func goToRoot() {
        navigationPath = []
        selectedNodeID = nil
    }
}
