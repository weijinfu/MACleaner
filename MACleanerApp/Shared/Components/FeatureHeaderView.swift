import MACleanerCore
import SwiftUI

struct FeatureHeaderView: View {
    @AppStorage("app.language") private var languageRawValue = AppLanguage.english.rawValue

    let feature: CleanerFeature

    private var language: AppLanguage {
        AppLanguage.from(languageRawValue)
    }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            GradientIconView(systemName: feature.systemImageName, size: 48)

            VStack(alignment: .leading, spacing: 8) {
                Text(feature.localizedTitle(language))
                    .font(.largeTitle.weight(.semibold))
                Text(feature.localizedSummary(language))
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .glassPanel(cornerRadius: 16, padding: 16)
    }
}
