import Foundation

public enum LargeFileScanEvent: Sendable {
    case file(LargeFileCandidate)
    case progress(ScanProgressSnapshot)
    case skipped(ScanIssue)
}

public protocol LargeFileScanServicing: Sendable {
    func scan(rootURL: URL, minimumSize: Int64) -> AsyncThrowingStream<LargeFileScanEvent, Error>
}

public final class LargeFileScanService: LargeFileScanServicing, @unchecked Sendable {
    private let enumerator: any FileSystemEnumerating
    private let metadataProvider: any FileMetadataProviding

    public init(
        enumerator: any FileSystemEnumerating = DefaultFileSystemEnumerator(),
        metadataProvider: any FileMetadataProviding = DefaultFileMetadataProvider()
    ) {
        self.enumerator = enumerator
        self.metadataProvider = metadataProvider
    }

    public func scan(rootURL: URL, minimumSize: Int64) -> AsyncThrowingStream<LargeFileScanEvent, Error> {
        AsyncThrowingStream { continuation in
            let task = Task.detached(priority: .utility) { [enumerator, metadataProvider] in
                do {
                    for try await event in enumerator.enumerate(from: rootURL) {
                        try Task.checkCancellation()
                        switch event {
                        case .item(let item):
                            guard !item.isDirectory else { continue }
                            let metadata = try await metadataProvider.metadata(for: item.url)
                            guard metadata.logicalSize >= minimumSize else { continue }
                            continuation.yield(.file(LargeFileCandidate(
                                url: item.url,
                                name: metadata.localizedName,
                                logicalSize: metadata.logicalSize,
                                allocatedSize: metadata.allocatedSize,
                                modifiedAt: metadata.contentModificationDate
                            )))
                        case .progress(let snapshot):
                            continuation.yield(.progress(snapshot))
                        case .skipped(let issue):
                            continuation.yield(.skipped(issue))
                        }
                    }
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
}
