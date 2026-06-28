import Foundation

public struct ScanIssue: Identifiable, Hashable, Sendable {
    public enum Severity: String, Hashable, Sendable {
        case info
        case warning
        case error
    }

    public let id: UUID
    public let url: URL?
    public let severity: Severity
    public let message: String

    public init(
        id: UUID = UUID(),
        url: URL?,
        severity: Severity,
        message: String
    ) {
        self.id = id
        self.url = url
        self.severity = severity
        self.message = message
    }
}
