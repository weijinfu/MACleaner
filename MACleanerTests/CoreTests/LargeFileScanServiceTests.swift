import Foundation
import MACleanerCore
import XCTest

final class LargeFileScanServiceTests: XCTestCase {
    func testScanReturnsOnlyFilesAtOrAboveThreshold() async throws {
        let fixture = try TemporaryFixture()
        defer { fixture.cleanup() }

        let small = fixture.url.appendingPathComponent("small.txt")
        let large = fixture.url.appendingPathComponent("large.txt")
        try Data("abc".utf8).write(to: small)
        try Data("0123456789".utf8).write(to: large)

        let service = LargeFileScanService()
        var results: [LargeFileCandidate] = []

        for try await event in service.scan(rootURL: fixture.url, minimumSize: 5) {
            if case .file(let file) = event {
                results.append(file)
            }
        }

        XCTAssertEqual(results.map { $0.url.resolvingSymlinksInPath() }, [large.resolvingSymlinksInPath()])
    }
}
