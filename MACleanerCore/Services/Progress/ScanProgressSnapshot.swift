import Foundation

public struct ScanProgressSnapshot: Equatable, Sendable {
    public var discoveredItemCount: Int
    public var processedItemCount: Int
    public var scannedByteCount: Int64
    public var currentURL: URL?
    public var skippedIssues: [ScanIssue]

    public init(
        discoveredItemCount: Int = 0,
        processedItemCount: Int = 0,
        scannedByteCount: Int64 = 0,
        currentURL: URL? = nil,
        skippedIssues: [ScanIssue] = []
    ) {
        self.discoveredItemCount = discoveredItemCount
        self.processedItemCount = processedItemCount
        self.scannedByteCount = scannedByteCount
        self.currentURL = currentURL
        self.skippedIssues = skippedIssues
    }
}
