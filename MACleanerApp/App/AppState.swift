import Foundation
import MACleanerCore
import Observation

@MainActor
@Observable
final class AppState {
    var menuBarSummary: HealthSummary?
    var isRefreshingMenuBarSummary = false
    var dashboardSummary: HealthSummary?
    var isRunningSmartOverviewScan = false
    var cachedApplications: [ApplicationRecord] = []
    var cachedCacheItems: [CacheItem] = []
    var cachedStartupItems: [StartupItem] = []
    var cachedLoginItems: [LoginItem] = []

    private let dependencies: AppDependencyContainer

    init(dependencies: AppDependencyContainer) {
        self.dependencies = dependencies
    }

    func refreshMenuBarSummary() {
        guard !isRefreshingMenuBarSummary else { return }
        isRefreshingMenuBarSummary = true
        Task {
            menuBarSummary = await dependencies.healthSummaryService.loadSummary()
            isRefreshingMenuBarSummary = false
        }
    }

    func runSmartOverviewScan() {
        guard !isRunningSmartOverviewScan else { return }
        isRunningSmartOverviewScan = true

        Task {
            async let applications = dependencies.applicationCatalogService.installedApplications()
            async let cacheItems = dependencies.cacheScanService.scanCaches()
            async let startupItems = dependencies.startupItemService.scanStartupItems()
            async let loginItems = dependencies.loginItemService.scanLoginItems()
            async let fullDiskAccessStatus = dependencies.permissionProvider.fullDiskAccessStatus()

            let resolvedApplications = await applications
            let resolvedCacheItems = await cacheItems
            let resolvedStartupItems = await startupItems
            let resolvedLoginItems = await loginItems
            let resolvedFullDiskAccessStatus = await fullDiskAccessStatus

            cachedApplications = resolvedApplications
            cachedCacheItems = resolvedCacheItems
            cachedStartupItems = resolvedStartupItems
            cachedLoginItems = resolvedLoginItems
            dashboardSummary = HealthSummary(
                applicationCount: resolvedApplications.count,
                cacheReclaimableSize: resolvedCacheItems.reduce(0) { $0 + $1.size },
                startupItemCount: resolvedStartupItems.count,
                fullDiskAccessStatus: resolvedFullDiskAccessStatus
            )
            menuBarSummary = dashboardSummary
            isRunningSmartOverviewScan = false
        }
    }
}
