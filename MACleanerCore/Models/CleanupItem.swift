import Foundation

public struct CleanupLocation: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let category: String
    public let url: URL
    public let isBroadContainer: Bool

    public init(id: String, name: String, category: String, url: URL, isBroadContainer: Bool = true) {
        self.id = id
        self.name = name
        self.category = category
        self.url = url
        self.isBroadContainer = isBroadContainer
    }
}

public struct CleanupItem: Identifiable, Hashable, Sendable {
    public let id: URL
    public let name: String
    public let category: String
    public let url: URL
    public let size: Int64

    public init(name: String, category: String, url: URL, size: Int64) {
        self.id = url.standardizedFileURL
        self.name = name
        self.category = category
        self.url = url
        self.size = size
    }
}
