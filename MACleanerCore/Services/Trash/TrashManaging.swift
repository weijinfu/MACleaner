import Foundation

public struct TrashResult: Identifiable, Equatable, Sendable {
    public let id: URL
    public let originalURL: URL
    public let trashedURL: URL?
    public let errorDescription: String?

    public var succeeded: Bool { errorDescription == nil }

    public init(originalURL: URL, trashedURL: URL?, errorDescription: String?) {
        self.id = originalURL.standardizedFileURL
        self.originalURL = originalURL
        self.trashedURL = trashedURL
        self.errorDescription = errorDescription
    }
}

public protocol TrashManaging: Sendable {
    func trash(_ url: URL) async -> TrashResult
    func trash(_ urls: [URL]) async -> [TrashResult]
}
