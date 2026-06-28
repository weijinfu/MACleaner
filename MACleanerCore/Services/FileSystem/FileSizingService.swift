import Foundation

public protocol FileSizingServicing: Sendable {
    func sizeOfItem(at url: URL) async -> Int64
}

public final class FileSizingService: FileSizingServicing, @unchecked Sendable {
    private let metadataProvider: any FileMetadataProviding
    private let enumerator: any FileSystemEnumerating

    public init(
        metadataProvider: any FileMetadataProviding = DefaultFileMetadataProvider(),
        enumerator: any FileSystemEnumerating = DefaultFileSystemEnumerator()
    ) {
        self.metadataProvider = metadataProvider
        self.enumerator = enumerator
    }

    public func sizeOfItem(at url: URL) async -> Int64 {
        do {
            let metadata = try await metadataProvider.metadata(for: url)
            guard metadata.isDirectory else {
                return max(metadata.allocatedSize, metadata.logicalSize)
            }

            var total: Int64 = 0
            for try await event in enumerator.enumerate(from: url) {
                guard case .item(let item) = event, !item.isDirectory else {
                    continue
                }
                if let fileMetadata = try? await metadataProvider.metadata(for: item.url) {
                    total += max(fileMetadata.allocatedSize, fileMetadata.logicalSize)
                }
            }
            return total
        } catch {
            return 0
        }
    }
}
