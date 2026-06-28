import Foundation

public struct FileMetadata: Equatable, Sendable {
    public let url: URL
    public let localizedName: String
    public let isDirectory: Bool
    public let logicalSize: Int64
    public let allocatedSize: Int64
    public let creationDate: Date?
    public let contentModificationDate: Date?
    public let lastAccessDate: Date?

    public init(
        url: URL,
        localizedName: String,
        isDirectory: Bool,
        logicalSize: Int64,
        allocatedSize: Int64,
        creationDate: Date?,
        contentModificationDate: Date?,
        lastAccessDate: Date?
    ) {
        self.url = url
        self.localizedName = localizedName
        self.isDirectory = isDirectory
        self.logicalSize = logicalSize
        self.allocatedSize = allocatedSize
        self.creationDate = creationDate
        self.contentModificationDate = contentModificationDate
        self.lastAccessDate = lastAccessDate
    }
}

public protocol FileMetadataProviding: Sendable {
    func metadata(for url: URL) async throws -> FileMetadata
}
