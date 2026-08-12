import MACleanerCore
import SwiftUI

struct RootView: View {
    @AppStorage("app.language") private var languageRawValue = AppLanguage.english.rawValue
    @State private var viewModel: RootViewModel

    init(dependencies: AppDependencyContainer) {
        _viewModel = State(initialValue: RootViewModel(dependencies: dependencies))
    }

    var body: some View {
        let language = AppLanguage.from(languageRawValue)
        let selectedFeature = viewModel.selectedFeature(language: language)

        HStack(spacing: 0) {
            SidebarView(
                features: viewModel.visibleFeatures(language: language),
                selection: $viewModel.selection
            )
            .frame(width: 224)

            VStack(spacing: 0) {
                FeatureDetailView(feature: selectedFeature) { feature in
                    viewModel.selection = feature
                }
            }
        }
        .background(MACleanerTheme.windowBackground)
        .frame(minWidth: 980, minHeight: 680)
        .preferredColorScheme(.dark)
    }
}
