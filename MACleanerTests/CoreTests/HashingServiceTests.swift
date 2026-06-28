import Foundation
import MACleanerCore
import XCTest

final class HashingServiceTests: XCTestCase {
    func testSHA256HashUsesKnownDigest() async throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer {
            try? FileManager.default.removeItem(at: directory)
        }

        let file = directory.appendingPathComponent("sample.txt")
        try Data("MACleaner".utf8).write(to: file)

        let hash = try await SHA256HashingService(chunkSize: 4).sha256(for: file)

        XCTAssertEqual(hash.algorithm, "SHA256")
        XCTAssertEqual(hash.hexDigest, "3c25b75fcd0222b7390e6612f8beaf47fc6ef854e7c97759d40772998894e205")
    }
}
