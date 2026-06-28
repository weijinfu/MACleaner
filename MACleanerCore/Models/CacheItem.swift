import Foundation

public struct CacheLocation: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let category: String
    public let url: URL
    public let requiresFullDiskAccess: Bool

    public init(id: String, name: String, category: String, url: URL, requiresFullDiskAccess: Bool) {
        self.id = id
        self.name = name
        self.category = category
        self.url = url
        self.requiresFullDiskAccess = requiresFullDiskAccess
    }
}

public struct CacheItem: Identifiable, Hashable, Sendable {
    public let id: URL
    public let name: String
    public let category: String
    public let url: URL
    public let size: Int64
    public let requiresFullDiskAccess: Bool
    public let issue: ScanIssue?

    public init(
        name: String,
        category: String,
        url: URL,
        size: Int64,
        requiresFullDiskAccess: Bool,
        issue: ScanIssue? = nil
    ) {
        self.id = url.standardizedFileURL
        self.name = name
        self.category = category
        self.url = url
        self.size = size
        self.requiresFullDiskAccess = requiresFullDiskAccess
        self.issue = issue
    }
}
