import Foundation
import MACleanerCore
import SwiftUI

struct AppDependencyContainer {
    let fileEnumerator: any FileSystemEnumerating
    let metadataProvider: any FileMetadataProviding
    let sizingService: any FileSizingServicing
    let trashManager: any TrashManaging
    let hashingService: any HashingServicing
    let permissionProvider: any PermissionProviding
    let applicationCatalogService: any ApplicationCatalogServicing
    let diskScanService: any DiskScanServicing
    let largeFileScanService: any LargeFileScanServicing
    let duplicateDetectionService: any DuplicateDetectionServicing
    let cacheScanService: any CacheScanServicing
    let developerCleanupScanService: any CleanupScanServicing
    let packageCleanupScanService: any CleanupScanServicing
    let startupItemService: any StartupItemServicing
    let loginItemService: any LoginItemServicing
    let healthSummaryService: any HealthSummaryServicing

    static func production() -> AppDependencyContainer {
        let metadataProvider = DefaultFileMetadataProvider()
        let enumerator = DefaultFileSystemEnumerator()
        let hashingService = SHA256HashingService()
        let codeSignatureProvider = CodeSignatureProvider()
        let sizingService = FileSizingService(metadataProvider: metadataProvider, enumerator: enumerator)
        let cacheScanService = CacheScanService(sizingService: sizingService)
        let startupItemService = StartupItemService()
        let loginItemService = LoginItemService()
        let applicationCatalogService = ApplicationCatalogService(
            metadataProvider: metadataProvider,
            sizingService: sizingService,
            codeSignatureProvider: codeSignatureProvider
        )
        return AppDependencyContainer(
            fileEnumerator: enumerator,
            metadataProvider: metadataProvider,
            sizingService: sizingService,
            trashManager: DefaultTrashManager(),
            hashingService: hashingService,
            permissionProvider: SystemPermissionProvider(),
            applicationCatalogService: applicationCatalogService,
            diskScanService: DiskScanService(metadataProvider: metadataProvider, maxConcurrentChildScans: 2),
            largeFileScanService: LargeFileScanService(
                enumerator: enumerator,
                metadataProvider: metadataProvider
            ),
            duplicateDetectionService: DuplicateDetectionService(
                enumerator: enumerator,
                metadataProvider: metadataProvider,
                hashingService: hashingService
            ),
            cacheScanService: cacheScanService,
            developerCleanupScanService: GenericCleanupScanService(
                locationProvider: DeveloperCleanupLocationProvider(),
                sizingService: sizingService
            ),
            packageCleanupScanService: GenericCleanupScanService(
                locationProvider: PackageManagerCleanupLocationProvider(),
                sizingService: sizingService
            ),
            startupItemService: startupItemService,
            loginItemService: loginItemService,
            healthSummaryService: HealthSummaryService(
                applicationCatalogService: applicationCatalogService,
                cacheScanService: cacheScanService,
                startupItemService: startupItemService,
                permissionProvider: SystemPermissionProvider()
            )
        )
    }
}

private struct AppDependencyContainerKey: EnvironmentKey {
    static let defaultValue = AppDependencyContainer.production()
}

extension EnvironmentValues {
    var appDependencies: AppDependencyContainer {
        get { self[AppDependencyContainerKey.self] }
        set { self[AppDependencyContainerKey.self] = newValue }
    }
}
