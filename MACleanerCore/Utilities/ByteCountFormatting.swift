import Foundation

public enum ByteCountFormatting {
    public static func string(fromByteCount byteCount: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: byteCount, countStyle: .file)
    }
}
