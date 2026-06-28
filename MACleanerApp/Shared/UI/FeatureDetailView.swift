import MACleanerCore
import SwiftUI

struct FeatureDetailView: View {
    @AppStorage("app.language") private var languageRawValue = AppLanguage.english.rawValue

    let feature: CleanerFeature
    let navigate: (CleanerFeature) -> Void

    init(feature: CleanerFeature, navigate: @escaping (CleanerFeature) -> Void = { _ in }) {
        self.feature = feature
        self.navigate = navigate
    }

    private var language: AppLanguage {
        AppLanguage.from(languageRawValue)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if feature != .dashboard {
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        ProductHeaderView(feature: feature)

                        PermissionBannerView()
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 20)
                    .padding(.bottom, 14)
                }
                .frame(maxHeight: 164)
                .background(Color(red: 0.020, green: 0.032, blue: 0.060).opacity(0.44))
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(Color.white.opacity(0.08))
                        .frame(height: 1)
                }
            }

            Group {
                switch feature {
                case .dashboard:
                    DashboardView(navigate: navigate)
                case .applicationUninstaller:
                    ApplicationUninstallerView()
                case .diskAnalyzer:
                    DiskAnalyzerView()
                case .storageVisualization:
                    StorageVisualizationView()
                case .largeFileScanner:
                    LargeFileScannerView()
                case .duplicateFinder:
                    DuplicateFinderView()
                case .cacheCleaner:
                    CacheCleanerView()
                case .developerCleanup:
                    CleanupFeatureView(kind: .developer)
                case .packageCleanup:
                    CleanupFeatureView(kind: .packageManager)
                case .startupItems:
                    StartupItemsView()
                case .loginItems:
                    LoginItemsView()
                }
            }
            .padding(.horizontal, feature == .dashboard ? 0 : 22)
            .padding(.bottom, feature == .dashboard ? 0 : 22)
        }
        .background(MACleanerTheme.windowBackground.ignoresSafeArea())
    }
}
