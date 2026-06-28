import Foundation

public struct LargeFileCandidate: Identifiable, Hashable, Sendable {
    public let id: URL
    public let url: URL
    public let name: String
    public let logicalSize: Int64
    public let allocatedSize: Int64
    public let modifiedAt: Date?

    public init(url: URL, name: String, logicalSize: Int64, allocatedSize: Int64, modifiedAt: Date?) {
        self.id = url.standardizedFileURL
        self.url = url
        self.name = name
        self.logicalSize = logicalSize
        self.allocatedSize = allocatedSize
        self.modifiedAt = modifiedAt
    }
}
