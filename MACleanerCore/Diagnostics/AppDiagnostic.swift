import Foundation

public struct AppDiagnostic: Identifiable, Hashable, Sendable {
    public enum Category: String, Hashable, Sendable {
        case permissions
        case scanning
        case trash
        case metadata
    }

    public let id: UUID
    public let category: Category
    public let message: String
    public let url: URL?

    public init(id: UUID = UUID(), category: Category, message: String, url: URL? = nil) {
        self.id = id
        self.category = category
        self.message = message
        self.url = url
    }
}
