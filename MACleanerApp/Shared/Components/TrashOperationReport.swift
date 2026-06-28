import Foundation
import MACleanerCore

struct TrashOperationReport: Identifiable {
    let id = UUID()
    let results: [TrashResult]

    var successCount: Int {
        results.filter(\.succeeded).count
    }

    var failureCount: Int {
        results.count - successCount
    }

    var succeededURLs: Set<URL> {
        Set(results.filter(\.succeeded).map(\.originalURL))
    }
}
