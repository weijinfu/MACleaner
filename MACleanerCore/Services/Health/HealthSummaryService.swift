import Foundation

public protocol HealthSummaryServicing: Sendable {
    func loadSummary() async -> HealthSummary
}

public final class HealthSummaryService: HealthSummaryServicing, @unchecked Sendable {
    private let applicationCatalogService: any ApplicationCatalogServicing
    private let cacheScanService: any CacheScanServicing
    private let startupItemService: any StartupItemServicing
    private let permissionProvider: any PermissionProviding

    public init(
        applicationCatalogService: any ApplicationCatalogServicing,
        cacheScanService: any CacheScanServicing,
        startupItemService: any StartupItemServicing,
        permissionProvider: any PermissionProviding
    ) {
        self.applicationCatalogService = applicationCatalogService
        self.cacheScanService = cacheScanService
        self.startupItemService = startupItemService
        self.permissionProvider = permissionProvider
    }

    public func loadSummary() async -> HealthSummary {
        async let applications = applicationCatalogService.installedApplications()
        async let caches = cacheScanService.scanCaches()
        async let startupItems = startupItemService.scanStartupItems()
        async let fullDiskAccessStatus = permissionProvider.fullDiskAccessStatus()

        return await HealthSummary(
            applicationCount: applications.count,
            cacheReclaimableSize: caches.reduce(0) { $0 + $1.size },
            startupItemCount: startupItems.count,
            fullDiskAccessStatus: fullDiskAccessStatus
        )
    }
}
