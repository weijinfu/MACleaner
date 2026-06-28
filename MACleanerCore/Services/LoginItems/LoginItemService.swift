import Foundation

public protocol LoginItemServicing: Sendable {
    func scanLoginItems() async -> [LoginItem]
}

public final class LoginItemService: LoginItemServicing, @unchecked Sendable {
    private let fileManager: FileManager
    private let roots: [(URL, LoginItem.Source, Bool)]

    public init(fileManager: FileManager = .default, roots: [(URL, LoginItem.Source, Bool)]? = nil) {
        self.fileManager = fileManager
        let homeLibrary = fileManager.homeDirectoryForCurrentUser.appendingPathComponent("Library", isDirectory: true)
        self.roots = roots ?? [
            (homeLibrary.appendingPathComponent("LaunchAgents", isDirectory: true), .launchAgent, true),
            (homeLibrary.appendingPathComponent("Application Support/com.apple.backgroundtaskmanagementagent/backgrounditems.btm", isDirectory: false), .backgroundItem, true),
            (homeLibrary.appendingPathComponent("Preferences/com.apple.loginitems.plist", isDirectory: false), .legacyLoginItem, true)
        ]
    }

    public func scanLoginItems() async -> [LoginItem] {
        await Task.detached(priority: .utility) { [fileManager, roots] in
            var items: [LoginItem] = []

            for (root, source, isUserScoped) in roots where fileManager.fileExists(atPath: root.path) {
                if root.hasDirectoryPath {
                    let urls = (try? fileManager.contentsOfDirectory(at: root, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles])) ?? []
                    for url in urls where url.pathExtension == "plist" {
                        if let item = Self.itemFromPlist(at: url, source: source, isUserScoped: isUserScoped) {
                            items.append(item)
                        }
                    }
                } else {
                    items.append(LoginItem(
                        url: root,
                        name: root.deletingPathExtension().lastPathComponent,
                        source: source,
                        command: root.path(percentEncoded: false),
                        isUserScoped: isUserScoped
                    ))
                }
            }

            return Array(Set(items)).sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        }.value
    }

    private static func itemFromPlist(at url: URL, source: LoginItem.Source, isUserScoped: Bool) -> LoginItem? {
        guard let data = try? Data(contentsOf: url),
              let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any] else {
            return nil
        }

        let label = plist["Label"] as? String ?? url.deletingPathExtension().lastPathComponent
        let program = plist["Program"] as? String
        let arguments = plist["ProgramArguments"] as? [String]
        let command = program ?? arguments?.joined(separator: " ") ?? "Unknown"

        return LoginItem(url: url, name: label, source: source, command: command, isUserScoped: isUserScoped)
    }
}
