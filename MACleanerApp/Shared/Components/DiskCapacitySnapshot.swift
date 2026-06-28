import Foundation

struct DiskCapacitySnapshot: Equatable {
    let volumeName: String
    let totalBytes: Int64
    let availableBytes: Int64

    var usedBytes: Int64 {
        max(0, totalBytes - availableBytes)
    }

    var usedFraction: Double {
        guard totalBytes > 0 else { return 0 }
        return min(1, max(0, Double(usedBytes) / Double(totalBytes)))
    }

    static func load() async -> DiskCapacitySnapshot? {
        await Task.detached(priority: .utility) {
            let url = FileManager.default.homeDirectoryForCurrentUser
            let keys: Set<URLResourceKey> = [
                .volumeNameKey,
                .volumeTotalCapacityKey,
                .volumeAvailableCapacityForImportantUsageKey,
                .volumeAvailableCapacityKey
            ]

            guard let values = try? url.resourceValues(forKeys: keys),
                  let totalCapacity = values.volumeTotalCapacity,
                  totalCapacity > 0
            else {
                return nil
            }

            let availableCapacity = values.volumeAvailableCapacityForImportantUsage
                ?? values.volumeAvailableCapacity.map(Int64.init)
                ?? 0

            return DiskCapacitySnapshot(
                volumeName: values.volumeName ?? "Macintosh HD",
                totalBytes: Int64(totalCapacity),
                availableBytes: max(0, availableCapacity)
            )
        }.value
    }
}
