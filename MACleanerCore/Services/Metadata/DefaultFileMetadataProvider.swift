import Foundation

public final class DefaultFileMetadataProvider: FileMetadataProviding, @unchecked Sendable {
    private let fileManager: FileManager

    public init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
    }

    public func metadata(for url: URL) async throws -> FileMetadata {
        try await Task.detached(priority: .utility) {
            let keys: Set<URLResourceKey> = [
                .isDirectoryKey,
                .localizedNameKey,
                .fileSizeKey,
                .fileAllocatedSizeKey,
                .totalFileAllocatedSizeKey,
                .creationDateKey,
                .contentModificationDateKey,
                .contentAccessDateKey
            ]
            let values = try url.resourceValues(forKeys: keys)
            let logicalSize = Int64(values.fileSize ?? 0)
            let allocatedSize = Int64(values.totalFileAllocatedSize ?? values.fileAllocatedSize ?? 0)

            return FileMetadata(
                url: url,
                localizedName: values.localizedName ?? url.lastPathComponent,
                isDirectory: values.isDirectory ?? false,
                logicalSize: logicalSize,
                allocatedSize: allocatedSize,
                creationDate: values.creationDate,
                contentModificationDate: values.contentModificationDate,
                lastAccessDate: values.contentAccessDate
            )
        }.value
    }
}
