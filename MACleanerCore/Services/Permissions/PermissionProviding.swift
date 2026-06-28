import Foundation

public enum FullDiskAccessStatus: Equatable, Sendable {
    case unknown
    case likelyLimited
    case likelyAvailable
}

public struct FullDiskAccessGuidance: Equatable, Sendable {
    public let title: String
    public let message: String
    public let settingsURL: URL?

    public init(title: String, message: String, settingsURL: URL?) {
        self.title = title
        self.message = message
        self.settingsURL = settingsURL
    }

    public static let standard = FullDiskAccessGuidance(
        title: "Full Disk Access may be required",
        message: "Some protected folders cannot be scanned unless MACleaner is granted Full Disk Access in System Settings.",
        settingsURL: URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles")
    )
}

public protocol PermissionProviding: Sendable {
    func fullDiskAccessStatus() async -> FullDiskAccessStatus
    func fullDiskAccessGuidance() -> FullDiskAccessGuidance
}
