import Foundation
import MACleanerCore
import XCTest

final class GenericCleanupScanServiceTests: XCTestCase {
    func testGenericCleanupScanReturnsChildrenForBroadContainers() async throws {
        let fixture = try TemporaryFixture()
        defer { fixture.cleanup() }

        let cacheRoot = fixture.url.appendingPathComponent("CacheRoot", isDirectory: true)
        try FileManager.default.createDirectory(at: cacheRoot, withIntermediateDirectories: true)
        let child = cacheRoot.appendingPathComponent("artifact")
        try Data("artifact".utf8).write(to: child)

        let service = GenericCleanupScanService(locationProvider: StaticCleanupLocationProvider(locations: [
            CleanupLocation(id: "test", name: "Test Cache", category: "Tests", url: cacheRoot)
        ]))

        let items = await service.scanCleanupItems()

        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items[0].url.resolvingSymlinksInPath(), child.resolvingSymlinksInPath())
        XCTAssertEqual(items[0].category, "Test Cache")
    }
}

private struct StaticCleanupLocationProvider: CleanupLocationProviding {
    let locations: [CleanupLocation]

    func cleanupLocations() -> [CleanupLocation] {
        locations
    }
}
