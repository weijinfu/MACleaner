import Foundation
import MACleanerCore
import XCTest

final class HealthSummaryServiceTests: XCTestCase {
    func testHealthSummaryAggregatesServices() async {
        let service = HealthSummaryService(
            applicationCatalogService: StubApplicationCatalogService(),
            cacheScanService: StubCacheScanService(),
            startupItemService: StubStartupItemService(),
            permissionProvider: StubPermissionProvider()
        )

        let summary = await service.loadSummary()

        XCTAssertEqual(summary.applicationCount, 2)
        XCTAssertEqual(summary.cacheReclaimableSize, 30)
        XCTAssertEqual(summary.startupItemCount, 1)
        XCTAssertEqual(summary.fullDiskAccessStatus, .likelyLimited)
    }
}

private struct StubApplicationCatalogService: ApplicationCatalogServicing {
    func installedApplications() async -> [ApplicationRecord] {
        [
            ApplicationRecord(url: URL(fileURLWithPath: "/A.app"), name: "A", bundleIdentifier: "a", version: "1", installSize: 1, publisher: nil, lastOpened: nil),
            ApplicationRecord(url: URL(fileURLWithPath: "/B.app"), name: "B", bundleIdentifier: "b", version: "1", installSize: 1, publisher: nil, lastOpened: nil)
        ]
    }

    func relatedFiles(for application: ApplicationRecord) async -> [RelatedApplicationFile] {
        []
    }
}

private struct StubCacheScanService: CacheScanServicing {
    func scanCaches() async -> [CacheItem] {
        [
            CacheItem(name: "A", category: "C", url: URL(fileURLWithPath: "/cache-a"), size: 10, requiresFullDiskAccess: false),
            CacheItem(name: "B", category: "C", url: URL(fileURLWithPath: "/cache-b"), size: 20, requiresFullDiskAccess: false)
        ]
    }
}

private struct StubStartupItemService: StartupItemServicing {
    func scanStartupItems() async -> [StartupItem] {
        [
            StartupItem(url: URL(fileURLWithPath: "/agent.plist"), label: "agent", kind: .launchAgent, command: "true", runAtLoad: true, keepAlive: false, isUserScoped: true)
        ]
    }
}

private struct StubPermissionProvider: PermissionProviding {
    func fullDiskAccessStatus() async -> FullDiskAccessStatus {
        .likelyLimited
    }

    func fullDiskAccessGuidance() -> FullDiskAccessGuidance {
        .standard
    }
}
