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

        ZStack {
            PosterBackdrop()

            HStack(spacing: 0) {
                SidebarView(
                    features: viewModel.visibleFeatures(language: language),
                    selection: $viewModel.selection
                )
                .frame(width: 236)

                VStack(spacing: 0) {
                    FeatureDetailView(feature: selectedFeature) { feature in
                        viewModel.selection = feature
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .posterPanel(cornerRadius: 22, borderOpacity: 0.16, shadowOpacity: 0.34)
            .padding(14)
            .ignoresSafeArea(.container, edges: .top)
        }
        .frame(minWidth: 1180, minHeight: 760)
        .preferredColorScheme(.dark)
    }
}

private struct PosterBackdrop: View {
    var body: some View {
        ZStack {
            MACleanerTheme.posterSurface

            RadialGradient(
                colors: [
                    Color(red: 0.36, green: 0.22, blue: 0.95).opacity(0.42),
                    .clear
                ],
                center: .bottomLeading,
                startRadius: 80,
                endRadius: 760
            )

            RadialGradient(
                colors: [
                    Color(red: 0.11, green: 0.45, blue: 0.90).opacity(0.28),
                    .clear
                ],
                center: .bottomTrailing,
                startRadius: 120,
                endRadius: 860
            )

            LinearGradient(
                colors: [
                    .clear,
                    Color(red: 0.18, green: 0.12, blue: 0.42).opacity(0.26)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .ignoresSafeArea()
    }
}
