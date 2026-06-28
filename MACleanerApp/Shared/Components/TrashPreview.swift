import Foundation
import MACleanerCore

struct TrashPreviewItem: Identifiable, Hashable {
    let id: URL
    let url: URL
    let name: String
    let category: String
    let size: Int64?

    init(url: URL, name: String? = nil, category: String, size: Int64? = nil) {
        self.id = url.standardizedFileURL
        self.url = url
        self.name = name ?? url.lastPathComponent
        self.category = category
        self.size = size
    }
}

struct TrashPreview: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let message: String
    let items: [TrashPreviewItem]

    var urls: [URL] {
        items.map(\.url)
    }

    var totalKnownSize: Int64 {
        items.reduce(0) { $0 + ($1.size ?? 0) }
    }
}
