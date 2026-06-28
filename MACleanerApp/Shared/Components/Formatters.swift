import Foundation
import MACleanerCore

enum AppFormatters {
    static func bytes(_ value: Int64) -> String {
        ByteCountFormatting.string(fromByteCount: value)
    }

    static func date(_ date: Date?) -> String {
        guard let date else { return "Unknown" }
        return date.formatted(date: .abbreviated, time: .omitted)
    }
}
