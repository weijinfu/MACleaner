import Foundation

public enum DuplicateDetectionEvent: Sendable {
    case progress(ScanProgressSnapshot)
    case group(DuplicateGroup)
    case skipped(ScanIssue)
}

public protocol DuplicateDetectionServicing: Sendable {
    func findDuplicates(rootURL: URL) -> AsyncThrowingStream<DuplicateDetectionEvent, Error>
}

public final class DuplicateDetectionService: DuplicateDetectionServicing, @unchecked Sendable {
    private let enumerator: any FileSystemEnumerating
    private let metadataProvider: any FileMetadataProviding
    private let hashingService: any HashingServicing
    private let maxConcurrentHashTasks: Int

    public init(
        enumerator: any FileSystemEnumerating = DefaultFileSystemEnumerator(),
        metadataProvider: any FileMetadataProviding = DefaultFileMetadataProvider(),
        hashingService: any HashingServicing = SHA256HashingService(),
        maxConcurrentHashTasks: Int = 4
    ) {
        self.enumerator = enumerator
        self.metadataProvider = metadataProvider
        self.hashingService = hashingService
        self.maxConcurrentHashTasks = max(1, maxConcurrentHashTasks)
    }

    public func findDuplicates(rootURL: URL) -> AsyncThrowingStream<DuplicateDetectionEvent, Error> {
        AsyncThrowingStream { continuation in
            let task = Task.detached(priority: .utility) { [enumerator, metadataProvider, hashingService, maxConcurrentHashTasks] in
                do {
                    var bySize: [Int64: [LargeFileCandidate]] = [:]

                    for try await event in enumerator.enumerate(from: rootURL) {
                        try Task.checkCancellation()
                        switch event {
                        case .item(let item):
                            guard !item.isDirectory else { continue }
                            let metadata = try await metadataProvider.metadata(for: item.url)
                            guard metadata.logicalSize > 0 else { continue }
                            bySize[metadata.logicalSize, default: []].append(LargeFileCandidate(
                                url: item.url,
                                name: metadata.localizedName,
                                logicalSize: metadata.logicalSize,
                                allocatedSize: metadata.allocatedSize,
                                modifiedAt: metadata.contentModificationDate
                            ))
                        case .progress(let snapshot):
                            continuation.yield(.progress(snapshot))
                        case .skipped(let issue):
                            continuation.yield(.skipped(issue))
                        }
                    }

                    for (size, files) in bySize where files.count > 1 {
                        try Task.checkCancellation()
                        let byHash = try await Self.hashCandidates(
                            files,
                            size: size,
                            hashingService: hashingService,
                            maxConcurrentHashTasks: maxConcurrentHashTasks,
                            continuation: continuation
                        )

                        for (_, hashMatches) in byHash where hashMatches.count > 1 {
                            let confirmed = try await Self.confirmByteMatches(hashMatches)
                            for group in confirmed where group.files.count > 1 {
                                continuation.yield(.group(group))
                            }
                        }
                    }

                    continuation.finish()
                } catch is CancellationError {
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }

            continuation.onTermination = { _ in
                task.cancel()
            }
        }
    }

    private static func hashCandidates(
        _ files: [LargeFileCandidate],
        size: Int64,
        hashingService: any HashingServicing,
        maxConcurrentHashTasks: Int,
        continuation: AsyncThrowingStream<DuplicateDetectionEvent, Error>.Continuation
    ) async throws -> [String: [DuplicateFile]] {
        var byHash: [String: [DuplicateFile]] = [:]
        var nextIndex = 0

        try await withThrowingTaskGroup(of: HashCandidateResult.self) { group in
            func enqueueNextIfPossible() {
                guard nextIndex < files.count else { return }
                let file = files[nextIndex]
                nextIndex += 1
                group.addTask {
                    do {
                        let hash = try await hashingService.sha256(for: file.url)
                        return .hashed(DuplicateFile(
                            url: file.url,
                            name: file.name,
                            size: size,
                            hash: hash.hexDigest
                        ))
                    } catch {
                        return .failed(file.url, error.localizedDescription)
                    }
                }
            }

            for _ in 0..<min(maxConcurrentHashTasks, files.count) {
                enqueueNextIfPossible()
            }

            while let result = try await group.next() {
                try Task.checkCancellation()
                switch result {
                case .hashed(let file):
                    byHash[file.hash, default: []].append(file)
                case .failed(let url, let message):
                    continuation.yield(.skipped(ScanIssue(url: url, severity: .warning, message: message)))
                }
                enqueueNextIfPossible()
            }
        }

        return byHash
    }

    private static func confirmByteMatches(_ files: [DuplicateFile]) async throws -> [DuplicateGroup] {
        var groups: [[DuplicateFile]] = []

        for file in files {
            try Task.checkCancellation()
            var inserted = false
            for index in groups.indices {
                if try await byteContentsEqual(file.url, groups[index][0].url) {
                    groups[index].append(file)
                    inserted = true
                    break
                }
            }
            if !inserted {
                groups.append([file])
            }
        }

        return groups.map { DuplicateGroup(size: $0[0].size, files: $0) }
    }

    private static func byteContentsEqual(_ lhs: URL, _ rhs: URL) async throws -> Bool {
        try await Task.detached(priority: .utility) {
            let lhsHandle = try FileHandle(forReadingFrom: lhs)
            let rhsHandle = try FileHandle(forReadingFrom: rhs)
            defer {
                try? lhsHandle.close()
                try? rhsHandle.close()
            }

            while true {
                try Task.checkCancellation()
                let lhsData = try lhsHandle.read(upToCount: 1024 * 1024) ?? Data()
                let rhsData = try rhsHandle.read(upToCount: 1024 * 1024) ?? Data()

                if lhsData != rhsData {
                    return false
                }
                if lhsData.isEmpty {
                    return true
                }
            }
        }.value
    }
}

private enum HashCandidateResult: Sendable {
    case hashed(DuplicateFile)
    case failed(URL, String)
}
