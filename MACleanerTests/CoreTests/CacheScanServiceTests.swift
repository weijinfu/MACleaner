import Foundation
import MACleanerCore
import XCTest

final class CacheScanServiceTests: XCTestCase {
    func testCacheScanReturnsChildItemsInsteadOfRootLocation() async throws {
        let fixture = try TemporaryFixture()
        defer { fixture.cleanup() }

        let root = fixture.url.appendingPathComponent("Caches", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let child = root.appendingPathComponent("com.example.cache")
        try Data("cache-data".utf8).write(to: child)

        let service = CacheScanService(
            locationProvider: StaticCacheLocationProvider(location: CacheLocation(
                id: "test-cache",
                name: "Test Cache",
                category: "Tests",
                url: root,
                requiresFullDiskAccess: false
            ))
        )

        let items = await service.scanCaches()

        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items[0].url.resolvingSymlinksInPath(), child.resolvingSymlinksInPath())
        XCTAssertEqual(items[0].category, "Test Cache")
    }
}

private struct StaticCacheLocationProvider: CacheLocationProviding {
    let location: CacheLocation

    func cacheLocations() -> [CacheLocation] {
        [location]
    }
}
