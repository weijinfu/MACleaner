import Foundation
import MACleanerCore
import Observation

@MainActor
@Observable
final class RootViewModel {
    var selection: CleanerFeature?
    var searchText: String = ""

    private let dependencies: AppDependencyContainer
    private let allFeatures: [CleanerFeature] = CleanerFeature.allCases

    init(dependencies: AppDependencyContainer) {
        self.dependencies = dependencies
        self.selection = CleanerFeature.dashboard
    }

    func visibleFeatures(language: AppLanguage) -> [CleanerFeature] {
        let trimmedSearch = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedSearch.isEmpty else {
            return allFeatures
        }

        return allFeatures.filter { feature in
            feature.localizedTitle(language).localizedCaseInsensitiveContains(trimmedSearch)
                || feature.localizedSummary(language).localizedCaseInsensitiveContains(trimmedSearch)
        }
    }

    func selectedFeature(language: AppLanguage) -> CleanerFeature {
        let features = visibleFeatures(language: language)
        if let selection, features.contains(selection) {
            return selection
        }
        return features.first ?? .dashboard
    }

    func selectFirstVisibleFeatureIfNeeded(language: AppLanguage) {
        let features = visibleFeatures(language: language)
        guard !features.contains(selectedFeature(language: language)) else {
            return
        }
        selection = features.first
    }
}
