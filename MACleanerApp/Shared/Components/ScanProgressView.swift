import MACleanerCore
import SwiftUI

struct ScanProgressView: View {
    let title: String
    let progress: ScanProgressSnapshot
    let cancel: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            ProgressView()
                .controlSize(.small)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                Text(progress.currentURL?.path(percentEncoded: false) ?? "Preparing scan...")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }

            Spacer()

            Button("Cancel", action: cancel)
                .keyboardShortcut(.cancelAction)
                .help("Cancel the current scan")
        }
        .padding(12)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title). \(progress.processedItemCount) items processed.")
    }
}
