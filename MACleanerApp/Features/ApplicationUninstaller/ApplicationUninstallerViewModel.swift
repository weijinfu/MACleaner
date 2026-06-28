import Foundation
import MACleanerCore
import Observation

@MainActor
@Observable
final class ApplicationUninstallerViewModel {
    var applications: [ApplicationRecord] = []
    var relatedFiles: [RelatedApplicationFile] = []
    var selectedApplicationID: ApplicationRecord.ID?
    var selectedRelatedFileIDs: Set<RelatedApplicationFile.ID> = []
    var searchText = ""
    var isScanning = false
    var isLoadingRelatedFiles = false
    var errorMessage: String?
    var pendingTrashURLs: [URL] = []
    var trashPreview: TrashPreview?
    var trashReport: TrashOperationReport?

    private let catalogService: any ApplicationCatalogServicing
    private let trashManager: any TrashManaging
    private let onApplicationsChanged: ([ApplicationRecord]) -> Void
    private var scanTask: Task<Void, Never>?
    private var relatedTask: Task<Void, Never>?

    init(
        dependencies: AppDependencyContainer,
        initialApplications: [ApplicationRecord] = [],
        onApplicationsChanged: @escaping ([ApplicationRecord]) -> Void = { _ in }
    ) {
        self.catalogService = dependencies.applicationCatalogService
        self.trashManager = dependencies.trashManager
        self.applications = initialApplications
        self.selectedApplicationID = initialApplications.first?.id
        self.onApplicationsChanged = onApplicationsChanged
    }

    var filteredApplications: [ApplicationRecord] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return applications }
        return applications.filter {
            $0.name.localizedCaseInsensitiveContains(query)
                || $0.bundleIdentifier.localizedCaseInsensitiveContains(query)
        }
    }

    var selectedApplication: ApplicationRecord? {
        guard let selectedApplicationID else { return nil }
        return applications.first { $0.id == selectedApplicationID }
    }

    var selectedRelatedFiles: [RelatedApplicationFile] {
        relatedFiles.filter { selectedRelatedFileIDs.contains($0.id) }
    }

    var totalApplicationSize: Int64 {
        applications.reduce(0) { $0 + $1.installSize }
    }

    func scan() {
        scanTask?.cancel()
        isScanning = true
        errorMessage = nil
        scanTask = Task {
            let records = await catalogService.installedApplications()
            guard !Task.isCancelled else { return }
            applications = records
            selectedApplicationID = records.first?.id
            onApplicationsChanged(records)
            isScanning = false
            loadRelatedFilesForSelection()
        }
    }

    func loadRelatedFilesForSelection() {
        relatedTask?.cancel()
        relatedFiles = []
        selectedRelatedFileIDs = []
        guard let selectedApplication else { return }
        isLoadingRelatedFiles = true
        relatedTask = Task {
            let files = await catalogService.relatedFiles(for: selectedApplication)
            guard !Task.isCancelled else { return }
            relatedFiles = files
            isLoadingRelatedFiles = false
        }
    }

    func cancel() {
        scanTask?.cancel()
        relatedTask?.cancel()
        isScanning = false
        isLoadingRelatedFiles = false
    }

    func prepareTrashSelectedApplication() {
        guard let selectedApplication else { return }
        var items = [
            TrashPreviewItem(
                url: selectedApplication.url,
                name: selectedApplication.name,
                category: "Application",
                size: selectedApplication.installSize
            )
        ]
        items.append(contentsOf: relatedFiles.map {
            TrashPreviewItem(url: $0.url, name: $0.url.lastPathComponent, category: $0.category, size: $0.size)
        })
        trashPreview = TrashPreview(
            title: "Move app and related files to Trash?",
            message: "Review the app bundle and related files matched by bundle identifier.",
            items: items
        )
    }

    func prepareTrashSelectedRelatedFiles() {
        trashPreview = TrashPreview(
            title: "Move selected related files to Trash?",
            message: "Only selected related files will be moved. The app bundle is not included.",
            items: selectedRelatedFiles.map {
                TrashPreviewItem(url: $0.url, name: $0.url.lastPathComponent, category: $0.category, size: $0.size)
            }
        )
    }

    func confirmTrash(_ selectedPreviewItems: [TrashPreviewItem]? = nil) {
        let urls = selectedPreviewItems?.map(\.url) ?? trashPreview?.urls ?? pendingTrashURLs
        trashPreview = nil
        pendingTrashURLs = []
        Task {
            let results = await trashManager.trash(urls)
            trashReport = TrashOperationReport(results: results)
            let succeededURLs = Set(results.filter(\.succeeded).map(\.originalURL))
            applications.removeAll { succeededURLs.contains($0.url) }
            relatedFiles.removeAll { succeededURLs.contains($0.url) }
            selectedRelatedFileIDs = []
            onApplicationsChanged(applications)
        }
    }
}
