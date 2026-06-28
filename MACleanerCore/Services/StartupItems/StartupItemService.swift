import Foundation

public protocol StartupItemServicing: Sendable {
    func scanStartupItems() async -> [StartupItem]
}

public final class StartupItemService: StartupItemServicing, @unchecked Sendable {
    private let fileManager: FileManager
    private let roots: [(URL, StartupItem.Kind, Bool)]

    public init(fileManager: FileManager = .default, roots: [(URL, StartupItem.Kind, Bool)]? = nil) {
        self.fileManager = fileManager
        let homeLibrary = fileManager.homeDirectoryForCurrentUser.appendingPathComponent("Library", isDirectory: true)
        self.roots = roots ?? [
            (homeLibrary.appendingPathComponent("LaunchAgents", isDirectory: true), .launchAgent, true),
            (URL(fileURLWithPath: "/Library/LaunchAgents", isDirectory: true), .launchAgent, false),
            (URL(fileURLWithPath: "/Library/LaunchDaemons", isDirectory: true), .launchDaemon, false)
        ]
    }

    public func scanStartupItems() async -> [StartupItem] {
        await Task.detached(priority: .utility) { [fileManager, roots] in
            var items: [StartupItem] = []

            for (root, kind, isUserScoped) in roots where fileManager.fileExists(atPath: root.path) {
                guard let plistURLs = try? fileManager.contentsOfDirectory(
                    at: root,
                    includingPropertiesForKeys: nil,
                    options: [.skipsHiddenFiles]
                ) else {
                    continue
                }

                for url in plistURLs where url.pathExtension == "plist" {
                    guard let item = Self.startupItem(
                        at: url,
                        kind: kind,
                        isUserScoped: isUserScoped
                    ) else {
                        continue
                    }
                    items.append(item)
                }
            }

            return items.sorted { $0.label.localizedCaseInsensitiveCompare($1.label) == .orderedAscending }
        }.value
    }

    private static func startupItem(at url: URL, kind: StartupItem.Kind, isUserScoped: Bool) -> StartupItem? {
        guard let data = try? Data(contentsOf: url),
              let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any] else {
            return nil
        }

        let label = plist["Label"] as? String ?? url.deletingPathExtension().lastPathComponent
        let program = plist["Program"] as? String
        let arguments = plist["ProgramArguments"] as? [String]
        let command = program ?? arguments?.joined(separator: " ") ?? "Unknown"
        let runAtLoad = plist["RunAtLoad"] as? Bool ?? false
        let keepAlive = (plist["KeepAlive"] as? Bool) ?? ((plist["KeepAlive"] as? [String: Any]) != nil)

        return StartupItem(
            url: url,
            label: label,
            kind: kind,
            command: command,
            runAtLoad: runAtLoad,
            keepAlive: keepAlive,
            isUserScoped: isUserScoped
        )
    }
}
