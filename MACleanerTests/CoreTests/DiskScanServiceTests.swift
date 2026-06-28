import Foundation
import MACleanerCore
import XCTest

final class DiskScanServiceTests: XCTestCase {
    func testDiskScanAggregatesFileAndFolderCounts() async throws {
        let fixture = try TemporaryFixture()
        defer { fixture.cleanup() }

        let childDirectory = fixture.url.appendingPathComponent("Child", isDirectory: true)
        try FileManager.default.createDirectory(at: childDirectory, withIntermediateDirectories: true)
        try Data("abc".utf8).write(to: fixture.url.appendingPathComponent("root.txt"))
        try Data("defg".utf8).write(to: childDirectory.appendingPathComponent("child.txt"))

        let service = DiskScanService()
        var completedNode: DiskUsageNode?

        for try await event in service.scan(rootURL: fixture.url) {
            if case .completed(let node) = event {
                completedNode = node
            }
        }

        XCTAssertEqual(completedNode?.fileCount, 2)
        XCTAssertEqual(completedNode?.folderCount, 2)
        XCTAssertGreaterThanOrEqual(completedNode?.logicalSize ?? 0, 7)
    }

    func testDiskScanLimitsConcurrentChildScans() async throws {
        let fixture = try TemporaryFixture()
        defer { fixture.cleanup() }

        for index in 0..<8 {
            try Data("file".utf8).write(to: fixture.url.appendingPathComponent("file-\(index).txt"))
        }

        let metadataProvider = ConcurrentMetadataProvider()
        let service = DiskScanService(metadataProvider: metadataProvider, maxConcurrentChildScans: 2)

        for try await _ in service.scan(rootURL: fixture.url) {}

        let maxActive = await metadataProvider.maxActiveCount

        XCTAssertLessThanOrEqual(maxActive, 2)
        XCTAssertGreaterThan(maxActive, 1)
    }
}

private final class ConcurrentMetadataProvider: FileMetadataProviding, @unchecked Sendable {
    private let metrics = DiskMetadataMetrics()

    var maxActiveCount: Int {
        get async {
            await metrics.maxActiveCount
        }
    }

    func metadata(for url: URL) async throws -> FileMetadata {
        await metrics.enter()
        try await Task.sleep(nanoseconds: 20_000_000)
        do {
            let values = try url.resourceValues(forKeys: [
                .isDirectoryKey,
                .localizedNameKey,
                .fileSizeKey,
                .fileAllocatedSizeKey,
                .totalFileAllocatedSizeKey,
                .creationDateKey,
                .contentModificationDateKey,
                .contentAccessDateKey
            ])

            let metadata = FileMetadata(
                url: url,
                localizedName: values.localizedName ?? url.lastPathComponent,
                isDirectory: values.isDirectory ?? false,
                logicalSize: Int64(values.fileSize ?? 0),
                allocatedSize: Int64(values.totalFileAllocatedSize ?? values.fileAllocatedSize ?? 0),
                creationDate: values.creationDate,
                contentModificationDate: values.contentModificationDate,
                lastAccessDate: values.contentAccessDate
            )
            await metrics.leave()
            return metadata
        } catch {
            await metrics.leave()
            throw error
        }
    }
}

private actor DiskMetadataMetrics {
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
