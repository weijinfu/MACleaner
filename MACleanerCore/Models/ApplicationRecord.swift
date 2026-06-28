import Foundation

public struct ApplicationRecord: Identifiable, Hashable, Sendable {
    public let id: URL
    public let url: URL
    public let name: String
    public let bundleIdentifier: String
    public let version: String
    public let installSize: Int64
    public let publisher: String?
    public let lastOpened: Date?

    public init(
        url: URL,
        name: String,
        bundleIdentifier: String,
        version: String,
        installSize: Int64,
        publisher: String?,
        lastOpened: Date?
    ) {
        self.id = url.standardizedFileURL
        self.url = url
        self.name = name
        self.bundleIdentifier = bundleIdentifier
        self.version = version
        self.installSize = installSize
        self.publisher = publisher
        self.lastOpened = lastOpened
    }
}

public struct RelatedApplicationFile: Identifiable, Hashable, Sendable {
    public let id: URL
    public let url: URL
    public let category: String
    public let size: Int64

    public init(url: URL, category: String, size: Int64) {
        self.id = url.standardizedFileURL
        self.url = url
        self.category = category
        self.size = size
    }
}
