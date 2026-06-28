import Foundation
import MACleanerCore
import XCTest

final class FileMetadataProviderTests: XCTestCase {
    func testMetadataReadsBasicFileValues() async throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer {
            try? FileManager.default.removeItem(at: directory)
        }

        let file = directory.appendingPathComponent("metadata.txt")
        try Data("metadata".utf8).write(to: file)

        let metadata = try await DefaultFileMetadataProvider().metadata(for: file)

        XCTAssertEqual(metadata.url, file)
        XCTAssertEqual(metadata.localizedName, "metadata.txt")
        XCTAssertFalse(metadata.isDirectory)
        XCTAssertEqual(metadata.logicalSize, 8)
        XCTAssertGreaterThanOrEqual(metadata.allocatedSize, 0)
    }
}
