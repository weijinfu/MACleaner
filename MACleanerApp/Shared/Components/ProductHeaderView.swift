import MACleanerCore
import SwiftUI

struct ProductHeaderView: View {
    @AppStorage("app.language") private var languageRawValue = AppLanguage.english.rawValue

    let feature: CleanerFeature

    private var language: AppLanguage {
        AppLanguage.from(languageRawValue)
    }

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            GradientIconView(systemName: feature.systemImageName, size: 50)

            VStack(alignment: .leading, spacing: 3) {
                Text(feature.localizedTitle(language))
                    .font(.title2.weight(.semibold))
                Text(feature.localizedSummary(language))
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Spacer()
        }
        .glassPanel(cornerRadius: 16, padding: 16)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(feature.localizedTitle(language)). \(feature.localizedSummary(language))")
    }
}
