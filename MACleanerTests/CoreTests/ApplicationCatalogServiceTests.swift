import Foundation
import MACleanerCore
import XCTest

final class ApplicationCatalogServiceTests: XCTestCase {
    func testInstalledApplicationsRecursivelyDiscoversBundlesAndUsesSignaturePublisher() async throws {
        let fixture = try TemporaryFixture()
        defer { fixture.cleanup() }

        let nestedDirectory = fixture.url.appendingPathComponent("Utilities", isDirectory: true)
        let appURL = nestedDirectory.appendingPathComponent("Fixture.app", isDirectory: true)
        let contentsURL = appURL.appendingPathComponent("Contents", isDirectory: true)
        try FileManager.default.createDirectory(at: contentsURL, withIntermediateDirectories: true)

        let info: [String: String] = [
            "CFBundleIdentifier": "com.example.fixture",
            "CFBundleName": "Fixture",
            "CFBundleShortVersionString": "1.2.3",
            "NSHumanReadableCopyright": "Info Publisher"
        ]
        let plistData = try PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0)
        try plistData.write(to: contentsURL.appendingPathComponent("Info.plist"))

        let service = ApplicationCatalogService(
            sizingService: FixedSizingService(size: 42),
            codeSignatureProvider: StaticCodeSignatureProvider(metadata: CodeSignatureMetadata(
                publisher: "Signed Publisher",
                teamIdentifier: "TEAMID",
                isSigned: true
            )),
            applicationRoots: [fixture.url]
        )

        let apps = await service.installedApplications()

        XCTAssertEqual(apps.count, 1)
        XCTAssertEqual(apps[0].name, "Fixture")
        XCTAssertEqual(apps[0].bundleIdentifier, "com.example.fixture")
        XCTAssertEqual(apps[0].version, "1.2.3")
        XCTAssertEqual(apps[0].publisher, "Signed Publisher")
        XCTAssertEqual(apps[0].installSize, 42)
    }

    func testInstalledApplicationsLimitsConcurrentSizingWork() async throws {
        let fixture = try TemporaryFixture()
        defer { fixture.cleanup() }

        for index in 0..<6 {
            let appURL = fixture.url.appendingPathComponent("Fixture\(index).app", isDirectory: true)
            let contentsURL = appURL.appendingPathComponent("Contents", isDirectory: true)
            try FileManager.default.createDirectory(at: contentsURL, withIntermediateDirectories: true)
            let info: [String: String] = [
                "CFBundleIdentifier": "com.example.fixture\(index)",
                "CFBundleName": "Fixture\(index)",
                "CFBundleShortVersionString": "1.0"
            ]
            let data = try PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0)
            try data.write(to: contentsURL.appendingPathComponent("Info.plist"))
        }

        let sizingService = ConcurrentSizingService()
        let service = ApplicationCatalogService(
            sizingService: sizingService,
            codeSignatureProvider: StaticCodeSignatureProvider(metadata: CodeSignatureMetadata(
                publisher: nil,
                teamIdentifier: nil,
                isSigned: false
            )),
            applicationRoots: [fixture.url],
            maxConcurrentApplicationLoads: 2
        )

        let apps = await service.installedApplications()
        let maxActive = await sizingService.maxActiveCount

        XCTAssertEqual(apps.count, 6)
        XCTAssertLessThanOrEqual(maxActive, 2)
        XCTAssertGreaterThan(maxActive, 1)
    }
}

private struct StaticCodeSignatureProvider: CodeSignatureProviding {
    let metadata: CodeSignatureMetadata

    func signatureMetadata(for url: URL) async -> CodeSignatureMetadata {
        metadata
    }
}

private struct FixedSizingService: FileSizingServicing {
    let size: Int64

    func sizeOfItem(at url: URL) async -> Int64 {
        size
    }
}

private final class ConcurrentSizingService: FileSizingServicing, @unchecked Sendable {
    private let metrics = SizingMetrics()

    var maxActiveCount: Int {
        get async {
            await metrics.maxActiveCount
        }
    }

    func sizeOfItem(at url: URL) async -> Int64 {
        await metrics.enter()
        try? await Task.sleep(nanoseconds: 20_000_000)
        await metrics.leave()
        return 1
    }
}

private actor SizingMetrics {
    private var activeCount = 0
    private var maxActive = 0

    var maxActiveCount: Int { maxActive }

    func enter() {
        activeCount += 1
        maxActive = max(maxActive, activeCount)
    }

    func leave() {
        activeCount -= 1
    }
}
