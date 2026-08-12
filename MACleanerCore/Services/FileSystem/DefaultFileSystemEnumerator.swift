import Foundation

public final class DefaultFileSystemEnumerator: FileSystemEnumerating, @unchecked Sendable {
    private let fileManager: FileManager

    public init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
    }

    public func enumerate(from rootURL: URL) -> AsyncThrowingStream<FileSystemEvent, Error> {
        AsyncThrowingStream { continuation in
            let task = Task.detached(priority: .utility) { [fileManager] in
                Self.runEnumeration(rootURL: rootURL, fileManager: fileManager, continuation: continuation)
            }

            continuation.onTermination = { _ in
                task.cancel()
            }
        }
    }

    private static func runEnumeration(
        rootURL: URL,
        fileManager: FileManager,
        continuation: AsyncThrowingStream<FileSystemEvent, Error>.Continuation
    ) {
                var progress = ScanProgressSnapshot(currentURL: rootURL)
                let keys: [URLResourceKey] = [.isDirectoryKey, .isRegularFileKey, .fileSizeKey]

                guard let enumerator = fileManager.enumerator(
                    at: rootURL,
                    includingPropertiesForKeys: keys,
                    options: [.skipsHiddenFiles],
                    errorHandler: { url, error in
                        let issue = ScanIssue(url: url, severity: .warning, message: error.localizedDescription)
                        if progress.skippedIssues.count < 100 {
                            progress.skippedIssues.append(issue)
                        }
                        continuation.yield(.skipped(issue))
                        return true
                    }
                ) else {
                    continuation.finish(throwing: CocoaError(.fileReadNoSuchFile))
                    return
                }

                for case let url as URL in enumerator {
                    do {
                        try Task.checkCancellation()
                        let values = try url.resourceValues(forKeys: Set(keys))
                        let item = FileSystemItem(
                            url: url,
                            isDirectory: values.isDirectory ?? false,
                            logicalSize: values.fileSize.map(Int64.init)
                        )
                        progress.discoveredItemCount += 1
                        progress.processedItemCount += 1
                        progress.scannedByteCount += Int64(values.fileSize ?? 0)
                        progress.currentURL = url
                        continuation.yield(.item(item))

                        if progress.processedItemCount.isMultiple(of: 100) {
                            continuation.yield(.progress(progress))
                        }
                    } catch is CancellationError {
                        continuation.finish()
                        return
                    } catch {
                        let issue = ScanIssue(url: url, severity: .warning, message: error.localizedDescription)
                        if progress.skippedIssues.count < 100 {
                            progress.skippedIssues.append(issue)
                        }
                        continuation.yield(.skipped(issue))
                    }
                }

                continuation.yield(.progress(progress))
                continuation.finish()
    }
}
