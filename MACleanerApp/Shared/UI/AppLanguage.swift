import MACleanerCore
import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case simplifiedChinese = "zh-Hans"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .english:
            "English"
        case .simplifiedChinese:
            "简体中文"
        }
    }

    var nativeName: String {
        switch self {
        case .english:
            "English"
        case .simplifiedChinese:
            "中文"
        }
    }

    var isChinese: Bool {
        self == .simplifiedChinese
    }

    static func from(_ rawValue: String) -> AppLanguage {
        AppLanguage(rawValue: rawValue) ?? .english
    }
}

enum AppText {
    static func searchModules(_ language: AppLanguage) -> String {
        language.isChinese ? "搜索模块" : "Search modules"
    }

    static func dashboard(_ language: AppLanguage) -> String {
        language.isChinese ? "仪表盘" : "Dashboard"
    }

    static func settings(_ language: AppLanguage) -> String {
        language.isChinese ? "设置" : "Settings"
    }

    static func overview(_ language: AppLanguage) -> String {
        language.isChinese ? "概览" : "Overview"
    }

    static func cleaning(_ language: AppLanguage) -> String {
        language.isChinese ? "清理" : "Cleaning"
    }

    static func storage(_ language: AppLanguage) -> String {
        language.isChinese ? "存储" : "Storage"
    }

    static func system(_ language: AppLanguage) -> String {
        language.isChinese ? "系统" : "System"
    }
}

extension CleanerFeature {
    func localizedTitle(_ language: AppLanguage) -> String {
        guard language.isChinese else { return title }

        return switch self {
        case .dashboard:
            "仪表盘"
        case .applicationUninstaller:
            "应用卸载"
        case .diskAnalyzer:
            "磁盘分析"
        case .storageVisualization:
            "存储可视化"
        case .largeFileScanner:
            "大文件扫描"
        case .duplicateFinder:
            "重复文件"
        case .cacheCleaner:
            "缓存清理"
        case .developerCleanup:
            "开发工具清理"
        case .packageCleanup:
            "包管理器清理"
        case .startupItems:
            "启动项"
        case .loginItems:
            "登录项"
        }
    }

    func localizedSummary(_ language: AppLanguage) -> String {
        guard language.isChinese else { return summary }

        return switch self {
        case .dashboard:
            "查看系统清理机会、权限状态、启动负载和推荐操作。"
        case .applicationUninstaller:
            "发现已安装应用，并安全地将应用包及相关支持文件移到废纸篓。"
        case .diskAnalyzer:
            "递归扫描文件夹，统计逻辑大小、实际占用大小和项目数量。"
        case .storageVisualization:
            "用可视化层级展示磁盘占用比例，支持后续深入分析。"
        case .largeFileScanner:
            "查找超过设定阈值的大文件，并支持预览、定位和移到废纸篓。"
        case .duplicateFinder:
            "通过大小、SHA256 和字节比较分组识别重复文件。"
        case .cacheCleaner:
            "计算用户、开发工具、模拟器、浏览器和日志缓存的可回收空间。"
        case .developerCleanup:
            "查找 Xcode、Simulator、SwiftPM 等开发工具产生的可清理文件。"
        case .packageCleanup:
            "查找 Homebrew、npm、Yarn、pnpm、pip、Cargo、Gradle 和 Maven 缓存。"
        case .startupItems:
            "检查 LaunchAgents 和 LaunchDaemons，并安全处理选中的 plist。"
        case .loginItems:
            "检查可读取的用户登录项，并打开系统设置管理受保护条目。"
        }
    }
}
