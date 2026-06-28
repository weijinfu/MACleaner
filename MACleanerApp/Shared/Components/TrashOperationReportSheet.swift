import SwiftUI

struct TrashOperationReportSheet: View {
    let report: TrashOperationReport
    let dismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Trash Operation Complete")
                        .font(.title2.weight(.semibold))
                    Text("Review the result of each item moved to Trash.")
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            HStack {
                MetricCardView(title: "Succeeded", value: "\(report.successCount)", systemImage: "checkmark.circle")
                MetricCardView(title: "Failed", value: "\(report.failureCount)", systemImage: "exclamationmark.triangle")
                Spacer()
            }

            Table(report.results) {
                TableColumn("Item") { result in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(result.originalURL.lastPathComponent)
                        Text(result.originalURL.path)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                }
                TableColumn("Status") { result in
                    Label(
                        result.succeeded ? "Moved to Trash" : "Failed",
                        systemImage: result.succeeded ? "checkmark.circle" : "xmark.octagon"
                    )
                    .foregroundStyle(result.succeeded ? Color.primary : Color.red)
                }
                TableColumn("Detail") { result in
                    Text(result.errorDescription ?? result.trashedURL?.path ?? "")
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
            }
            .frame(minHeight: 260)

            HStack {
                Spacer()
                Button("Done", action: dismiss)
                    .keyboardShortcut(.defaultAction)
                    .help("Dismiss the trash operation report")
            }
        }
        .padding(20)
        .frame(minWidth: 760, minHeight: 460)
        .accessibilityElement(children: .contain)
    }
}
