import CryptoKit
import Foundation

public struct FileHash: Hashable, Sendable {
    public let algorithm: String
    public let hexDigest: String

    public init(algorithm: String, hexDigest: String) {
        self.algorithm = algorithm
        self.hexDigest = hexDigest
    }
}

public protocol HashingServicing: Sendable {
    func sha256(for url: URL) async throws -> FileHash
}

public final class SHA256HashingService: HashingServicing, @unchecked Sendable {
    private let chunkSize: Int

    public init(chunkSize: Int = 1024 * 1024) {
        self.chunkSize = chunkSize
    }

    public func sha256(for url: URL) async throws -> FileHash {
        try await Task.detached(priority: .utility) { [chunkSize] in
            let handle = try FileHandle(forReadingFrom: url)
            defer {
                try? handle.close()
            }

            var hasher = SHA256()
            while true {
                try Task.checkCancellation()
                guard let data = try handle.read(upToCount: chunkSize), !data.isEmpty else {
                    break
                }
                hasher.update(data: data)
            }

            let digest = hasher.finalize()
            let hex = digest.map { String(format: "%02x", $0) }.joined()
            return FileHash(algorithm: "SHA256", hexDigest: hex)
        }.value
    }
}
