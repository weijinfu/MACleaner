import SwiftUI

struct MetricCardView: View {
    let title: String
    let value: String
    let systemImage: String
    var gradient: LinearGradient = MACleanerTheme.accentGradient

    var body: some View {
        HStack(spacing: 14) {
            GradientIconView(systemName: systemImage, gradient: gradient, size: 42)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.tail)
                Text(value)
                    .font(.title3.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(minWidth: 170, minHeight: 86, alignment: .leading)
        .glassPanel(cornerRadius: 14)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title): \(value)")
        .help("\(title): \(value)")
    }
}
