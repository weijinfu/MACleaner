import Foundation
import MACleanerCore
import Observation

@MainActor
@Observable
final class DashboardViewModel {
    var summary: HealthSummary?
    var isLoading = false

    private let healthSummaryService: any HealthSummaryServicing

    init(dependencies: AppDependencyContainer) {
        self.healthSummaryService = dependencies.healthSummaryService
    }

    func refresh() {
        isLoading = true
        Task {
            summary = await healthSummaryService.loadSummary()
            isLoading = false
        }
    }
}
