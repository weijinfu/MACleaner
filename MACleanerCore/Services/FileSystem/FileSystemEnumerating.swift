import Foundation

public struct FileSystemItem: Identifiable, Hashable, Sendable {
    public let id: URL
    public let url: URL
    public let isDirectory: Bool

    public init(url: URL, isDirectory: Bool) {
        self.id = url.standardizedFileURL
        self.url = url
        self.isDirectory = isDirectory
    }
}

public enum FileSystemEvent: Sendable {
    case item(FileSystemItem)
    case skipped(ScanIssue)
    case progress(ScanProgressSnapshot)
}

public protocol FileSystemEnumerating: Sendable {
    func enumerate(from rootURL: URL) -> AsyncThrowingStream<FileSystemEvent, Error>
}
