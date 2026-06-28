import SwiftUI

struct FeatureStatusView: View {
    let milestone: String
    let capabilities: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 10) {
                Image(systemName: "hammer")
                    .foregroundStyle(.secondary)
                Text(milestone)
                    .font(.headline)
            }

            VStack(alignment: .leading, spacing: 10) {
                ForEach(capabilities, id: \.self) { capability in
                    Label(capability, systemImage: "checkmark.circle")
                        .foregroundStyle(.primary)
                }
            }
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
    }
}
