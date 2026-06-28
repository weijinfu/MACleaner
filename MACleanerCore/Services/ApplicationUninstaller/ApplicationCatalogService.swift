import Foundation

public protocol ApplicationCatalogServicing: Sendable {
    func installedApplications() async -> [ApplicationRecord]
    func relatedFiles(for application: ApplicationRecord) async -> [RelatedApplicationFile]
}

public final class ApplicationCatalogService: ApplicationCatalogServicing, @unchecked Sendable {
    private let fileManager: FileManager
    private let metadataProvider: any FileMetadataProviding
    private let sizingService: any FileSizingServicing
    private let codeSignatureProvider: any CodeSignatureProviding
    private let applicationRoots: [URL]
    private let maxConcurrentApplicationLoads: Int

    public init(
        fileManager: FileManager = .default,
        metadataProvider: any FileMetadataProviding = DefaultFileMetadataProvider(),
        sizingService: any FileSizingServicing = FileSizingService(),
        codeSignatureProvider: any CodeSignatureProviding = CodeSignatureProvider(),
        applicationRoots: [URL]? = nil,
        maxConcurrentApplicationLoads: Int = 4
    ) {
        self.fileManager = fileManager
        self.metadataProvider = metadataProvider
        self.sizingService = sizingService
        self.codeSignatureProvider = codeSignatureProvider
        self.applicationRoots = applicationRoots ?? [
            URL(fileURLWithPath: "/Applications", isDirectory: true),
            fileManager.homeDirectoryForCurrentUser.appendingPathComponent("Applications", isDirectory: true)
        ]
        self.maxConcurrentApplicationLoads = max(1, maxConcurrentApplicationLoads)
    }

    public func installedApplications() async -> [ApplicationRecord] {
        var urls: [URL] = []
        for root in applicationRoots where fileManager.fileExists(atPath: root.path) {
            urls.append(contentsOf: applicationBundleURLs(in: root))
        }

        let uniqueURLs = Array(Set(urls))
        let records = await loadApplicationRecords(from: uniqueURLs)
        return records.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    public func relatedFiles(for application: ApplicationRecord) async -> [RelatedApplicationFile] {
        let homeLibrary = fileManager.homeDirectoryForCurrentUser.appendingPathComponent("Library", isDirectory: true)
        let locations: [(String, URL)] = [
            ("Caches", homeLibrary.appendingPathComponent("Caches", isDirectory: true)),
            ("Application Support", homeLibrary.appendingPathComponent("Application Support", isDirectory: true)),
            ("Containers", homeLibrary.appendingPathComponent("Containers", isDirectory: true)),
            ("Preferences", homeLibrary.appendingPathComponent("Preferences", isDirectory: true)),
            ("Logs", homeLibrary.appendingPathComponent("Logs", isDirectory: true)),
            ("Saved Application State", homeLibrary.appendingPathComponent("Saved Application State", isDirectory: true))
        ]

        var related: [RelatedApplicationFile] = []
        for (category, directory) in locations where fileManager.fileExists(atPath: directory.path) {
            let matches = directMatches(in: directory, bundleIdentifier: application.bundleIdentifier)
            for url in matches {
                let size = await sizingService.sizeOfItem(at: url)
                related.append(RelatedApplicationFile(url: url, category: category, size: size))
            }
        }

        return related.sorted { $0.category == $1.category ? $0.url.lastPathComponent < $1.url.lastPathComponent : $0.category < $1.category }
    }

    private func applicationRecord(at url: URL) async -> ApplicationRecord? {
        guard let bundle = Bundle(url: url) else {
            return nil
        }

        let bundleIdentifier = bundle.bundleIdentifier ?? url.deletingPathExtension().lastPathComponent
        let name = bundle.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String
            ?? bundle.object(forInfoDictionaryKey: "CFBundleName") as? String
            ?? url.deletingPathExtension().lastPathComponent
        let version = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
            ?? bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String
            ?? "Unknown"
        let signature = await codeSignatureProvider.signatureMetadata(for: url)
        let publisher = signature.publisher
            ?? signature.teamIdentifier
            ?? bundle.object(forInfoDictionaryKey: "NSHumanReadableCopyright") as? String
        let metadata = try? await metadataProvider.metadata(for: url)
        let installSize = await sizingService.sizeOfItem(at: url)

        return ApplicationRecord(
            url: url,
            name: name,
            bundleIdentifier: bundleIdentifier,
            version: version,
            installSize: installSize,
            publisher: publisher,
            lastOpened: metadata?.lastAccessDate
        )
    }

    private func loadApplicationRecords(from urls: [URL]) async -> [ApplicationRecord] {
        var records: [ApplicationRecord] = []
        var nextIndex = 0

        await withTaskGroup(of: ApplicationRecord?.self) { group in
            func enqueueNextIfPossible() {
                guard nextIndex < urls.count else { return }
                let url = urls[nextIndex]
                nextIndex += 1
                group.addTask { [self] in
                    await applicationRecord(at: url)
                }
            }

            for _ in 0..<min(maxConcurrentApplicationLoads, urls.count) {
                enqueueNextIfPossible()
            }

            while let record = await group.next() {
                if let record {
                    records.append(record)
                }
                enqueueNextIfPossible()
            }
        }

        return records
    }

    private func applicationBundleURLs(in root: URL) -> [URL] {
        var applications: [URL] = []
        let keys: [URLResourceKey] = [.isDirectoryKey, .isPackageKey]

        if root.pathExtension == "app" {
            return [root]
        }

        guard let enumerator = fileManager.enumerator(
            at: root,
            includingPropertiesForKeys: keys,
            options: [.skipsHiddenFiles],
            errorHandler: { _, _ in true }
        ) else {
            return []
        }

        for case let url as URL in enumerator {
            guard url.pathExtension == "app" else {
                continue
            }
            applications.append(url)
            enumerator.skipDescendants()
        }

        return applications
    }

    private func directMatches(in directory: URL, bundleIdentifier: String) -> [URL] {
        guard let contents = try? fileManager.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil) else {
            return []
        }

        return contents.filter { url in
            let name = url.lastPathComponent
            return name == bundleIdentifier
                || name.hasPrefix("\(bundleIdentifier).")
                || name.hasPrefix("\(bundleIdentifier)_")
                || name == "\(bundleIdentifier).plist"
                || name == "\(bundleIdentifier).savedState"
        }
    }
}
