import Foundation

public struct DuplicateFile: Identifiable, Hashable, Sendable {
    public let id: URL
    public let url: URL
    public let name: String
    public let size: Int64
    public let hash: String

    public init(url: URL, name: String, size: Int64, hash: String) {
        self.id = url.standardizedFileURL
        self.url = url
        self.name = name
        self.size = size
        self.hash = hash
    }
}

public struct DuplicateGroup: Identifiable, Hashable, Sendable {
    public let id: String
    public let size: Int64
    public let files: [DuplicateFile]

    public init(size: Int64, files: [DuplicateFile]) {
        self.size = size
        self.files = files
        self.id = "\(size)-\(files.first?.hash ?? UUID().uuidString)"
    }

    public var reclaimableSize: Int64 {
        max(0, Int64(files.count - 1) * size)
    }
}
