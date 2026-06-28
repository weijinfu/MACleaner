import Foundation

public struct DiskUsageNode: Identifiable, Hashable, Sendable {
    public let id: URL
    public let url: URL
    public let name: String
    public let isDirectory: Bool
    public let logicalSize: Int64
    public let allocatedSize: Int64
    public let fileCount: Int
    public let folderCount: Int
    public let children: [DiskUsageNode]

    public init(
        url: URL,
        name: String,
        isDirectory: Bool,
        logicalSize: Int64,
        allocatedSize: Int64,
        fileCount: Int,
        folderCount: Int,
        children: [DiskUsageNode] = []
    ) {
        self.id = url.standardizedFileURL
        self.url = url
        self.name = name
        self.isDirectory = isDirectory
        self.logicalSize = logicalSize
        self.allocatedSize = allocatedSize
        self.fileCount = fileCount
        self.folderCount = folderCount
        self.children = children
    }
}
