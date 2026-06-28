import MACleanerCore
import SwiftUI

struct PermissionBannerView: View {
    @Environment(\.appDependencies) private var dependencies
    @AppStorage("scanner.showPermissionGuidance") private var showPermissionGuidance = true
    @AppStorage("app.language") private var languageRawValue = AppLanguage.english.rawValue
    @State private var fullDiskAccessStatus: FullDiskAccessStatus?

    private var language: AppLanguage {
        AppLanguage.from(languageRawValue)
    }

    var body: some View {
        Group {
            if showPermissionGuidance, fullDiskAccessStatus == .likelyLimited {
                banner
            }
        }
        .task {
            await refreshStatus()
        }
    }

    private var banner: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "lock.shield")
                .foregroundStyle(.secondary)
                .font(.title3)

            VStack(alignment: .leading, spacing: 6) {
                Text(language.isChinese ? "可能需要完全磁盘访问权限" : "Full Disk Access may be required")
                    .font(.headline)
                Text(language.isChinese ? "部分受保护文件夹无法扫描。请在系统设置中为 MACleaner 授予完全磁盘访问权限，然后重新启动应用。" : "Some protected folders cannot be scanned. Grant MACleaner Full Disk Access in System Settings, then restart the app.")
                    .foregroundStyle(.secondary)

                Button(language.isChinese ? "打开完全磁盘访问设置" : "Open Full Disk Access Settings") {
                    PermissionSettingsOpener.openFullDiskAccessSettings()
                }
                .buttonStyle(.link)
                .help(language.isChinese ? "打开 macOS 完全磁盘访问设置" : "Open macOS Full Disk Access settings")
            }
        }
        .padding(14)
        .glassPanel(cornerRadius: 12)
        .accessibilityElement(children: .combine)
    }

    private func refreshStatus() async {
        fullDiskAccessStatus = await dependencies.permissionProvider.fullDiskAccessStatus()
    }
}
