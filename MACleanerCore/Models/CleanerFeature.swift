import Foundation

public enum CleanerFeature: String, CaseIterable, Identifiable, Sendable {
    case dashboard
    case applicationUninstaller
    case diskAnalyzer
    case storageVisualization
    case largeFileScanner
    case duplicateFinder
    case cacheCleaner
    case developerCleanup
    case packageCleanup
    case startupItems
    case loginItems

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .dashboard:
            "Dashboard"
        case .applicationUninstaller:
            "Application Uninstaller"
        case .diskAnalyzer:
            "Disk Analyzer"
        case .storageVisualization:
            "Storage Visualization"
        case .largeFileScanner:
            "Large File Scanner"
        case .duplicateFinder:
            "Duplicate Finder"
        case .cacheCleaner:
            "Cache Cleaner"
        case .developerCleanup:
            "Developer Cleanup"
        case .packageCleanup:
            "Package Cleanup"
        case .startupItems:
            "Startup Items"
        case .loginItems:
            "Login Items"
        }
    }

    public var systemImageName: String {
        switch self {
        case .dashboard:
            "square.grid.2x2.fill"
        case .applicationUninstaller:
            "app.fill"
        case .diskAnalyzer:
            "internaldrive.fill"
        case .storageVisualization:
            "chart.pie.fill"
        case .largeFileScanner:
            "doc.text.magnifyingglass"
        case .duplicateFinder:
            "doc.on.doc.fill"
        case .cacheCleaner:
            "trash.fill"
        case .developerCleanup:
            "hammer.fill"
        case .packageCleanup:
            "shippingbox.fill"
        case .startupItems:
            "power"
        case .loginItems:
            "person.crop.circle.fill.badge.checkmark"
        }
    }

    public var summary: String {
        switch self {
        case .dashboard:
            "Review system cleanup opportunities, permission status, startup load, and quick next actions."
        case .applicationUninstaller:
            "Discover installed apps and safely move selected app bundles and related support files to Trash."
        case .diskAnalyzer:
            "Scan folders recursively and aggregate logical size, allocated size, and item counts."
        case .storageVisualization:
            "Visualize disk usage as a treemap-ready hierarchy with drill-down storage proportions."
        case .largeFileScanner:
            "Find files above a configurable size threshold with preview, reveal, and trash actions."
        case .duplicateFinder:
            "Group duplicate files with a staged size, SHA256, and byte-comparison pipeline."
        case .cacheCleaner:
            "Calculate reclaimable space in user, developer, simulator, browser, and log cache locations."
        case .developerCleanup:
            "Find Xcode, Simulator, SwiftPM, and developer-tool artifacts that can be reviewed and moved to Trash."
        case .packageCleanup:
            "Find Homebrew, npm, Yarn, pnpm, pip, Cargo, Gradle, and Maven cache artifacts."
        case .startupItems:
            "Inspect LaunchAgents and LaunchDaemons that start automatically and reveal or safely remove selected plists."
        case .loginItems:
            "Inspect readable user login/background items and open macOS Login Items settings for system-managed entries."
        }
    }
}
