import Foundation

public struct LoginItem: Identifiable, Hashable, Sendable {
    public enum Source: String, Hashable, Sendable {
        case legacyLoginItem = "Legacy Login Item"
        case backgroundItem = "Background Item"
        case launchAgent = "Launch Agent"
    }

    public let id: URL
    public let url: URL
    public let name: String
    public let source: Source
    public let command: String
    public let isUserScoped: Bool

    public init(url: URL, name: String, source: Source, command: String, isUserScoped: Bool) {
        self.id = url.standardizedFileURL
        self.url = url
        self.name = name
        self.source = source
        self.command = command
        self.isUserScoped = isUserScoped
    }
}
