import SwiftUI

@main
struct MACleanerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    private let dependencies: AppDependencyContainer
    @State private var appState: AppState

    init() {
        let dependencies = AppDependencyContainer.production()
        self.dependencies = dependencies
        _appState = State(initialValue: AppState(dependencies: dependencies))
    }

    var body: some Scene {
        WindowGroup("MACleaner", id: "main") {
            RootView(dependencies: dependencies)
                .environment(\.appDependencies, dependencies)
                .environment(appState)
        }
        .commands {
            MACleanerCommands()
        }

        Settings {
            SettingsView()
                .environment(\.appDependencies, dependencies)
                .environment(appState)
        }

        MenuBarExtra {
            MenuBarMonitorView(appState: appState)
                .environment(\.appDependencies, dependencies)
        } label: {
            MenuBarBroomIcon(size: 18)
        }
        .menuBarExtraStyle(.window)
    }
}
