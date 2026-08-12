import Foundation

public enum DiskScanEvent: Sendable {
    case progress(ScanProgressSnapshot)
    case completed(DiskUsageNode)
}

public protocol DiskScanServicing: Sendable {
    func scan(rootURL: URL) -> AsyncThrowingStream<DiskScanEvent, Error>
}

public final class DiskScanService: DiskScanServicing, @unchecked Sendable {
    private let metadataProvider: any FileMetadataProviding
    private let fileManager: FileManager
    private let maxConcurrentChildScans: Int

    public init(
        metadataProvider: any FileMetadataProviding = DefaultFileMetadataProvider(),
        fileManager: FileManager = .default,
        maxConcurrentChildScans: Int = 2
    ) {
        self.metadataProvider = metadataProvider
        self.fileManager = fileManager
        self.maxConcurrentChildScans = max(1, maxConcurrentChildScans)
    }

    public func scan(rootURL: URL) -> AsyncThrowingStream<DiskScanEvent, Error> {
        AsyncThrowingStream { continuation in
            let progress = ProgressBox()
            let task = Task.detached(priority: .utility) { [metadataProvider, fileManager, maxConcurrentChildScans] in
                do {
                    let node = try await Self.buildNode(
                        at: rootURL,
                        metadataProvider: metadataProvider,
                        fileManager: fileManager,
                        maxConcurrentChildScans: maxConcurrentChildScans,
                        progress: progress,
                        continuation: continuation
                    )
                    continuation.yield(.progress(await progress.snapshot))
                    continuation.yield(.completed(node))
                    continuation.finish()
                } catch is CancellationError {
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }

            continuation.onTermination = { _ in
                task.cancel()
            }
        }
    }

    private static func buildNode(
        at url: URL,
        metadataProvider: any FileMetadataProviding,
        fileManager: FileManager,
        maxConcurrentChildScans: Int,
        progress: ProgressBox,
        continuation: AsyncThrowingStream<DiskScanEvent, Error>.Continuation
    ) async throws -> DiskUsageNode {
        try Task.checkCancellation()
        let metadata = try await metadataProvider.metadata(for: url)
        await progress.record(url: url, byteCount: metadata.logicalSize)

        if await progress.shouldPublish {
            continuation.yield(.progress(await progress.snapshot))
        }

        guard metadata.isDirectory else {
            return DiskUsageNode(
                url: url,
                name: metadata.localizedName,
                isDirectory: false,
                logicalSize: metadata.logicalSize,
                allocatedSize: metadata.allocatedSize,
                fileCount: 1,
                folderCount: 0
            )
        }

        let childrenURLs = (try? fileManager.contentsOfDirectory(
            at: url,
            includingPropertiesForKeys: [.isDirectoryKey, .fileSizeKey, .fileAllocatedSizeKey],
            options: [.skipsHiddenFiles]
        )) ?? []

        var children: [DiskUsageNode] = []
        children.reserveCapacity(childrenURLs.count)
        var logicalSize = metadata.logicalSize
        var allocatedSize = metadata.allocatedSize
        var fileCount = 0
        var folderCount = 1

        let childResults = await buildChildNodes(
            childrenURLs,
            metadataProvider: metadataProvider,
            fileManager: fileManager,
            maxConcurrentChildScans: maxConcurrentChildScans,
            progress: progress,
            continuation: continuation
        )

        for result in childResults {
            switch result {
            case .node(let child):
                children.append(child)
                logicalSize += child.logicalSize
                allocatedSize += child.allocatedSize
                fileCount += child.fileCount
                folderCount += child.folderCount
            case .failed(let url, let message):
                await progress.skip(url: url, message: message)
            }
        }

        return DiskUsageNode(
            url: url,
            name: metadata.localizedName,
            isDirectory: true,
            logicalSize: logicalSize,
            allocatedSize: allocatedSize,
            fileCount: fileCount,
            folderCount: folderCount,
            children: children.sorted { $0.allocatedSize > $1.allocatedSize }
        )
    }

    private static func buildChildNodes(
        _ urls: [URL],
        metadataProvider: any FileMetadataProviding,
        fileManager: FileManager,
        maxConcurrentChildScans: Int,
        progress: ProgressBox,
        continuation: AsyncThrowingStream<DiskScanEvent, Error>.Continuation
    ) async -> [DiskChildScanResult] {
        var results: [DiskChildScanResult] = []
        results.reserveCapacity(urls.count)
        var nextIndex = 0

        await withTaskGroup(of: DiskChildScanResult.self) { group in
            func enqueueNextIfPossible() {
                guard nextIndex < urls.count else { return }
                let childURL = urls[nextIndex]
                nextIndex += 1

                group.addTask {
                    do {
                        let child = try await buildNode(
                            at: childURL,
                            metadataProvider: metadataProvider,
                            fileManager: fileManager,
                            maxConcurrentChildScans: maxConcurrentChildScans,
                            progress: progress,
                            continuation: continuation
                        )
                        return .node(child)
                    } catch {
                        return .failed(childURL, error.localizedDescription)
                    }
                }
            }

            for _ in 0..<min(maxConcurrentChildScans, urls.count) {
                enqueueNextIfPossible()
            }

            while let result = await group.next() {
                results.append(result)
                enqueueNextIfPossible()
            }
        }

        return results
    }
}

private enum DiskChildScanResult: Sendable {
    case node(DiskUsageNode)
    case failed(URL, String)
}

private actor ProgressBox {
    private var snapshotValue = ScanProgressSnapshot()
    private var eventCount = 0

    var snapshot: ScanProgressSnapshot { snapshotValue }

    var shouldPublish: Bool {
        eventCount.isMultiple(of: 100)
    }

    func record(url: URL, byteCount: Int64) {
        eventCount += 1
        snapshotValue.discoveredItemCount += 1
        snapshotValue.processedItemCount += 1
        snapshotValue.scannedByteCount += byteCount
        snapshotValue.currentURL = url
    }

    func skip(url: URL, message: String) {
        guard snapshotValue.skippedIssues.count < 100 else { return }
        snapshotValue.skippedIssues.append(ScanIssue(url: url, severity: .warning, message: message))
    }
}
