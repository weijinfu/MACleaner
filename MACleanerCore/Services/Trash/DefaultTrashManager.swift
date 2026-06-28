import Foundation

public final class DefaultTrashManager: TrashManaging, @unchecked Sendable {
    private let fileManager: FileManager

    public init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
    }

    public func trash(_ url: URL) async -> TrashResult {
        await Task.detached(priority: .userInitiated) { [fileManager] in
            var resultingURL: NSURL?
            do {
                try fileManager.trashItem(at: url, resultingItemURL: &resultingURL)
                return TrashResult(
                    originalURL: url,
                    trashedURL: resultingURL as URL?,
                    errorDescription: nil
                )
            } catch {
                return TrashResult(
                    originalURL: url,
                    trashedURL: nil,
                    errorDescription: error.localizedDescription
                )
            }
        }.value
    }

    public func trash(_ urls: [URL]) async -> [TrashResult] {
        var results: [TrashResult] = []
        results.reserveCapacity(urls.count)

        for url in urls {
            if Task.isCancelled {
                results.append(
                    TrashResult(
                        originalURL: url,
                        trashedURL: nil,
                        errorDescription: "Operation cancelled."
                    )
                )
                continue
            }
            results.append(await trash(url))
        }

        return results
    }
}
