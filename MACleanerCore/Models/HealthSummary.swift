import Foundation

public struct HealthSummary: Equatable, Sendable {
    public let applicationCount: Int
    public let cacheReclaimableSize: Int64
    public let startupItemCount: Int
    public let fullDiskAccessStatus: FullDiskAccessStatus

    public init(
        applicationCount: Int,
        cacheReclaimableSize: Int64,
        startupItemCount: Int,
        fullDiskAccessStatus: FullDiskAccessStatus
    ) {
        self.applicationCount = applicationCount
        self.cacheReclaimableSize = cacheReclaimableSize
        self.startupItemCount = startupItemCount
        self.fullDiskAccessStatus = fullDiskAccessStatus
    }
}
