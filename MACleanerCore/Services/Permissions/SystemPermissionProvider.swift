import Foundation

public final class SystemPermissionProvider: PermissionProviding, @unchecked Sendable {
    private let fileManager: FileManager

    public init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
    }

    public func fullDiskAccessStatus() async -> FullDiskAccessStatus {
        await Task.detached(priority: .utility) { [fileManager] in
            let home = fileManager.homeDirectoryForCurrentUser
            let protectedProbes = [
                home.appendingPathComponent("Library/Mail", isDirectory: true),
                home.appendingPathComponent("Library/Safari", isDirectory: true),
                home.appendingPathComponent("Library/Messages", isDirectory: true),
                home.appendingPathComponent("Library/Calendars", isDirectory: true)
            ]

            let existingProbes = protectedProbes.filter { probe in
                var isDirectory: ObjCBool = false
                return fileManager.fileExists(atPath: probe.path, isDirectory: &isDirectory) && isDirectory.boolValue
            }

            guard !existingProbes.isEmpty else {
                return .unknown
            }

            for probe in existingProbes {
                do {
                    _ = try fileManager.contentsOfDirectory(
                        at: probe,
                        includingPropertiesForKeys: nil,
                        options: [.skipsHiddenFiles]
                    )
                    return .likelyAvailable
                } catch let error as NSError {
                    if error.domain == NSCocoaErrorDomain && error.code == NSFileReadNoPermissionError {
                        return .likelyLimited
                    }
                    if error.domain == NSPOSIXErrorDomain && error.code == EACCES {
                        return .likelyLimited
                    }
                }
            }

            return .unknown
        }.value
    }

    public func fullDiskAccessGuidance() -> FullDiskAccessGuidance {
        .standard
    }
}
