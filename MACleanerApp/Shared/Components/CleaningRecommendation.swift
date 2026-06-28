import Foundation
import SwiftUI

enum CleaningRecommendationLevel: Int, Comparable {
    case recommended
    case review
    case caution

    static func < (lhs: CleaningRecommendationLevel, rhs: CleaningRecommendationLevel) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    var title: String {
        title(.english)
    }

    func title(_ language: AppLanguage) -> String {
        switch self {
        case .recommended:
            language.isChinese ? "推荐" : "Recommended"
        case .review:
            language.isChinese ? "需确认" : "Review First"
        case .caution:
            language.isChinese ? "谨慎" : "Caution"
        }
    }

    var systemImage: String {
        switch self {
        case .recommended:
            "checkmark.circle.fill"
        case .review:
            "eye.circle.fill"
        case .caution:
            "exclamationmark.triangle.fill"
        }
    }

    var color: Color {
        switch self {
        case .recommended:
            .green
        case .review:
            .yellow
        case .caution:
            .orange
        }
    }
}

struct CleaningRecommendation: Hashable {
    let level: CleaningRecommendationLevel
    let reason: String
}

enum CleaningRecommendationEngine {
    static func recommendation(for item: TrashPreviewItem, language: AppLanguage = .english) -> CleaningRecommendation {
        let path = item.url.path.lowercased()
        let category = item.category.lowercased()
        let name = item.name.lowercased()

        if path.hasSuffix(".app") || category.contains("application") {
            return CleaningRecommendation(
                level: .caution,
                reason: text(
                    language,
                    english: "App bundles should only be removed when you are sure the app is no longer needed.",
                    chinese: "应用本体只应在确认不再需要该应用时移到废纸篓。"
                )
            )
        }

        if category.contains("login")
            || category.contains("startup")
            || category.contains("launch")
            || path.contains("/launchagents/")
            || path.contains("/launchdaemons/")
        {
            return CleaningRecommendation(
                level: .caution,
                reason: text(
                    language,
                    english: "Startup and login items can change what launches automatically.",
                    chinese: "启动项和登录项会影响系统或应用的自动启动行为。"
                )
            )
        }

        if path.contains("/preferences/")
            || path.contains("/containers/")
            || path.contains("/application support/")
            || category.contains("preferences")
            || category.contains("container")
            || category.contains("support")
        {
            return CleaningRecommendation(
                level: .review,
                reason: text(
                    language,
                    english: "This may contain settings or app data. Reveal it in Finder if you are unsure.",
                    chinese: "这里可能包含设置或应用数据，不确定时请先在 Finder 中查看。"
                )
            )
        }

        if path.contains("/archives/")
            || name.contains(".xcarchive")
            || category.contains("archives")
        {
            return CleaningRecommendation(
                level: .review,
                reason: text(
                    language,
                    english: "Archives may be useful for releases or rollback. Review before cleaning.",
                    chinese: "归档可能用于发布或回滚，清理前建议确认。"
                )
            )
        }

        if path.contains("/caches/")
            || path.contains("/deriveddata/")
            || path.contains("/logs/")
            || path.contains("/cache")
            || category.contains("cache")
            || category.contains("deriveddata")
            || category.contains("log")
        {
            return CleaningRecommendation(
                level: .recommended,
                reason: text(
                    language,
                    english: "Usually safe to clean. Apps may regenerate this data later.",
                    chinese: "通常适合清理，应用后续可能会重新生成这些数据。"
                )
            )
        }

        if category.contains("duplicate") {
            return CleaningRecommendation(
                level: .review,
                reason: text(
                    language,
                    english: "Duplicate files should be checked so you keep the copy you want.",
                    chinese: "重复文件应先确认，避免移走你想保留的副本。"
                )
            )
        }

        if category.contains("large") || item.size ?? 0 > 500_000_000 {
            return CleaningRecommendation(
                level: .review,
                reason: text(
                    language,
                    english: "Large files may be personal documents or installers. Preview before cleaning.",
                    chinese: "大文件可能是个人文档、安装包或镜像，清理前建议预览。"
                )
            )
        }

        return CleaningRecommendation(
            level: .review,
            reason: text(
                language,
                english: "Review this item before moving it to Trash.",
                chinese: "移到废纸篓前请先确认该项目。"
            )
        )
    }

    static func summary(for items: [TrashPreviewItem]) -> [CleaningRecommendationLevel: Int] {
        Dictionary(grouping: items) { item in
            recommendation(for: item).level
        }
        .mapValues(\.count)
    }

    private static func text(_ language: AppLanguage, english: String, chinese: String) -> String {
        language.isChinese ? chinese : english
    }
}
