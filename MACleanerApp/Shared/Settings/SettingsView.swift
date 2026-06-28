import SwiftUI

struct SettingsView: View {
    @AppStorage("app.language") private var languageRawValue = AppLanguage.english.rawValue
    @AppStorage("safety.requirePreviewBeforeTrash") private var requirePreviewBeforeTrash = true
    @AppStorage("scanner.largeFileThresholdMB") private var largeFileThresholdMB = 100
    @AppStorage("scanner.showPermissionGuidance") private var showPermissionGuidance = true

    private var language: AppLanguage {
        AppLanguage.from(languageRawValue)
    }

    var body: some View {
        TabView {
            Form {
                Section(language.isChinese ? "语言" : "Language") {
                    Picker(language.isChinese ? "界面语言" : "Interface language", selection: $languageRawValue) {
                        ForEach(AppLanguage.allCases) { language in
                            Text(language.displayName)
                                .tag(language.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)

                    Text(language.isChinese ? "语言设置会立即应用到主导航、仪表盘和设置界面。" : "Language changes apply immediately to navigation, Dashboard, and Settings.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section(language.isChinese ? "安全" : "Safety") {
                    Toggle(
                        language.isChinese ? "移到废纸篓前必须预览" : "Require preview before moving files to Trash",
                        isOn: $requirePreviewBeforeTrash
                    )
                    Toggle(
                        language.isChinese ? "显示完全磁盘访问权限指引" : "Show Full Disk Access guidance",
                        isOn: $showPermissionGuidance
                    )
                }
            }
            .formStyle(.grouped)
            .scrollContentBackground(.hidden)
            .tabItem {
                Label(language.isChinese ? "通用" : "General", systemImage: "gearshape")
            }

            Form {
                Section(language.isChinese ? "大文件" : "Large Files") {
                    Stepper(
                        language.isChinese ? "默认阈值：\(largeFileThresholdMB) MB" : "Default threshold: \(largeFileThresholdMB) MB",
                        value: $largeFileThresholdMB,
                        in: 1...1_000_000,
                        step: 50
                    )
                }
            }
            .formStyle(.grouped)
            .scrollContentBackground(.hidden)
            .tabItem {
                Label(language.isChinese ? "扫描" : "Scanning", systemImage: "magnifyingglass")
            }
        }
        .scenePadding()
        .frame(width: 560, height: 320)
        .background(MACleanerTheme.windowBackground.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }
}
