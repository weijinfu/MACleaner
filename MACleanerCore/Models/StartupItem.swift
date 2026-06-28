import Foundation

public struct StartupItem: Identifiable, Hashable, Sendable {
    public enum Kind: String, Hashable, Sendable {
        case launchAgent = "Launch Agent"
        case launchDaemon = "Launch Daemon"
        case loginItem = "Login Item"
    }

    public let id: URL
    public let url: URL
    public let label: String
    public let kind: Kind
    public let command: String
    public let runAtLoad: Bool
    public let keepAlive: Bool
    public let isUserScoped: Bool

    public init(
        url: URL,
        label: String,
        kind: Kind,
        command: String,
        runAtLoad: Bool,
        keepAlive: Bool,
        isUserScoped: Bool
    ) {
        self.id = url.standardizedFileURL
        self.url = url
        self.label = label
        self.kind = kind
        self.command = command
        self.runAtLoad = runAtLoad
        self.keepAlive = keepAlive
        self.isUserScoped = isUserScoped
    }
}
