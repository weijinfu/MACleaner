import CryptoKit
import Foundation
import MACleanerCore
import XCTest

final class DuplicateDetectionServiceTests: XCTestCase {
    func testDuplicateDetectionHashesOnlySameSizeCandidates() async throws {
        let fixture = try TemporaryFixture()
        defer { fixture.cleanup() }

        let first = fixture.url.appendingPathComponent("first.txt")
        let second = fixture.url.appendingPathComponent("second.txt")
        let differentSameSize = fixture.url.appendingPathComponent("different.txt")
        let uniqueSize = fixture.url.appendingPathComponent("unique.txt")

        try Data("same".utf8).write(to: first)
        try Data("same".utf8).write(to: second)
        try Data("diff".utf8).write(to: differentSameSize)
        try Data("unique-size".utf8).write(to: uniqueSize)

        let hashingService = CountingHashingService()
        let service = DuplicateDetectionService(hashingService: hashingService)
        var groups: [DuplicateGroup] = []

        for try await event in service.findDuplicates(rootURL: fixture.url) {
            if case .group(let group) = event {
                groups.append(group)
            }
        }

        let hashedURLs = await hashingService.hashedURLs
        let normalizedHashedURLs = Set(hashedURLs.map { $0.resolvingSymlinksInPath() })
        XCTAssertEqual(normalizedHashedURLs, Set([first, second, differentSameSize].map { $0.resolvingSymlinksInPath() }))
        XCTAssertFalse(normalizedHashedURLs.contains(uniqueSize.resolvingSymlinksInPath()))
        XCTAssertEqual(groups.count, 1)
        XCTAssertEqual(Set(groups[0].files.map { $0.url.resolvingSymlinksInPath() }), Set([first, second].map { $0.resolvingSymlinksInPath() }))
    }

    func testDuplicateDetectionLimitsConcurrentHashing() async throws {
        let fixture = try TemporaryFixture()
        defer { fixture.cleanup() }

        for index in 0..<8 {
            let url = fixture.url.appendingPathComponent("candidate-\(index).txt")
            try Data(String(format: "%04d", index).utf8).write(to: url)
        }
        try Data("unique-size".utf8).write(to: fixture.url.appendingPathComponent("unique.txt"))

        let hashingService = ConcurrentCountingHashingService()
        let service = DuplicateDetectionService(
            hashingService: hashingService,
            maxConcurrentHashTasks: 2
        )

        for try await _ in service.findDuplicates(rootURL: fixture.url) {}

        let maxActive = await hashingService.maxActiveCount
        let hashedCount = await hashingService.hashedCount

        XCTAssertEqual(hashedCount, 8)
        XCTAssertLessThanOrEqual(maxActive, 2)
        XCTAssertGreaterThan(maxActive, 1)
    }
}

private actor CountingHashingService: HashingServicing {
    private(set) var hashedURLs: [URL] = []

    func sha256(for url: URL) async throws -> FileHash {
        hashedURLs.append(url)
        let data = try Data(contentsOf: url)
        let digest = SHA256.hash(data: data)
        return FileHash(
            algorithm: "SHA256",
            hexDigest: digest.map { String(format: "%02x", $0) }.joined()
        )
    }
}

private final class ConcurrentCountingHashingService: HashingServicing, @unchecked Sendable {
    private let metrics = HashingMetrics()

    var maxActiveCount: Int {
        get async {
            await metrics.maxActiveCount
        }
    }

    var hashedCount: Int {
        get async {
            await metrics.hashedCount
        }
    }

    func sha256(for url: URL) async throws -> FileHash {
        await metrics.enter()
        try await Task.sleep(nanoseconds: 20_000_000)
        let data = try Data(contentsOf: url)
        let digest = SHA256.hash(data: data)
        await metrics.leave()

        return FileHash(
            algorithm: "SHA256",
            hexDigest: digest.map { String(format: "%02x", $0) }.joined()
        )
    }
}

private actor HashingMetrics {
    private var activeCount = 0
    private var maxActive = 0
    private var count = 0

    var maxActiveCount: Int { maxActive }
    var hashedCount: Int { count }

    func enter() {
        activeCount += 1
        count += 1
        maxActive = max(maxActive, activeCount)
    }

    func leave() {
        activeCount -= 1
    }
}
