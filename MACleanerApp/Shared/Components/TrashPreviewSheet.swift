import SwiftUI

struct TrashPreviewSheet: View {
    let preview: TrashPreview
    let cancel: () -> Void
    let confirm: ([TrashPreviewItem]) -> Void

    @AppStorage("app.language") private var languageRawValue = AppLanguage.english.rawValue
    @State private var selectedItemIDs: Set<TrashPreviewItem.ID>

    init(preview: TrashPreview, cancel: @escaping () -> Void, confirm: @escaping ([TrashPreviewItem]) -> Void) {
        self.preview = preview
        self.cancel = cancel
        self.confirm = confirm
        _selectedItemIDs = State(initialValue: Set(preview.items.map(\.id)))
    }

    private var language: AppLanguage {
        AppLanguage.from(languageRawValue)
    }

    private var selectedItems: [TrashPreviewItem] {
        preview.items.filter { selectedItemIDs.contains($0.id) }
    }

    var body: some View {
        let recommendationSummary = CleaningRecommendationEngine.summary(for: preview.items)
        let hasCautionItems = (recommendationSummary[.caution] ?? 0) > 0

        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(preview.title)
                        .font(.title2.weight(.semibold))
                    Text(preview.message)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            HStack {
                MetricCardView(title: language.isChinese ? "项目" : "Items", value: "\(preview.items.count)", systemImage: "trash")
                MetricCardView(title: language.isChinese ? "已知大小" : "Known Size", value: AppFormatters.bytes(preview.totalKnownSize), systemImage: "internaldrive")
                MetricCardView(title: language.isChinese ? "将清理" : "Selected", value: "\(selectedItemIDs.count)", systemImage: "checklist.checked")
                Spacer()
            }

            VStack(alignment: .leading, spacing: 10) {
                Text(language.isChinese ? "推荐清理选项" : "Recommended Cleaning Options")
                    .font(.headline)

                HStack(spacing: 10) {
                    RecommendationBadge(
                        level: .recommended,
                        count: recommendationSummary[.recommended] ?? 0,
                        detail: language.isChinese ? "适合优先清理" : "Good candidates for cleaning",
                        language: language
                    )
                    RecommendationBadge(
                        level: .review,
                        count: recommendationSummary[.review] ?? 0,
                        detail: language.isChinese ? "建议先预览或定位" : "Preview or reveal first",
                        language: language
                    )
                    RecommendationBadge(
                        level: .caution,
                        count: recommendationSummary[.caution] ?? 0,
                        detail: language.isChinese ? "不建议自动清理" : "Avoid automatic cleanup",
                        language: language
                    )
                }

                Text(recommendationMessage(summary: recommendationSummary))
                    .font(.caption)
                    .foregroundStyle(.secondary)

                HStack(spacing: 8) {
                    Button(language.isChinese ? "仅选择推荐项" : "Recommended Only") {
                        select(levels: [.recommended])
                    }
                    .disabled((recommendationSummary[.recommended] ?? 0) == 0)
                    .buttonStyle(GlassButtonStyle())
                    .help(language.isChinese ? "只选择通常可再生成、适合清理的项目" : "Select only items that are usually safe to regenerate")

                    Button(language.isChinese ? "推荐 + 需确认" : "Recommended + Review") {
                        select(levels: [.recommended, .review])
                    }
                    .disabled(((recommendationSummary[.recommended] ?? 0) + (recommendationSummary[.review] ?? 0)) == 0)
                    .buttonStyle(GlassButtonStyle())
                    .help(language.isChinese ? "排除谨慎项，选择推荐项和需确认项" : "Select recommended and review-first items while excluding caution items")

                    Button(language.isChinese ? "全选" : "Select All") {
                        selectedItemIDs = Set(preview.items.map(\.id))
                    }
                    .buttonStyle(GlassButtonStyle())
                    .help(language.isChinese ? "选择预览列表里的全部项目" : "Select every item in this preview")
                }
            }
            .glassPanel(cornerRadius: 12, padding: 12)

            Table(preview.items, selection: $selectedItemIDs) {
                TableColumn(language.isChinese ? "名称" : "Name") { item in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.name)
                        Text(item.url.path)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                }
                TableColumn(language.isChinese ? "类别" : "Category", value: \.category)
                TableColumn(language.isChinese ? "大小" : "Size") { item in
                    Text(item.size.map(AppFormatters.bytes) ?? (language.isChinese ? "未知" : "Unknown"))
                }
                TableColumn(language.isChinese ? "建议" : "Recommendation") { item in
                    let recommendation = CleaningRecommendationEngine.recommendation(for: item, language: language)
                    Label(recommendation.level.title(language), systemImage: recommendation.level.systemImage)
                        .foregroundStyle(recommendation.level.color)
                        .help(recommendation.reason)
                }
            }
            .frame(minHeight: 260)

            HStack {
                Text(footerMessage(hasCautionItems: hasCautionItems))
                    .font(.caption)
                    .foregroundStyle(hasCautionItems ? .orange : .secondary)
                Spacer()
                Button(language.isChinese ? "取消" : "Cancel", role: .cancel, action: cancel)
                    .keyboardShortcut(.cancelAction)
                Button(moveButtonTitle, role: .destructive) {
                    confirm(selectedItems)
                }
                .disabled(selectedItemIDs.isEmpty)
                    .keyboardShortcut(.defaultAction)
                    .help(language.isChinese ? "将当前选中的项目移到废纸篓" : "Move the currently selected items to Trash")
            }
        }
        .padding(20)
        .frame(minWidth: 820, minHeight: 560)
        .accessibilityElement(children: .contain)
    }

    private func recommendationMessage(summary: [CleaningRecommendationLevel: Int]) -> String {
        let recommended = summary[.recommended] ?? 0
        let review = summary[.review] ?? 0
        let caution = summary[.caution] ?? 0

        if caution > 0 {
            return language.isChinese
                ? "\(caution) 个项目不适合作为自动清理项。确认前建议先定位或预览。"
                : "\(caution) item(s) should not be treated as automatic cleanup. Reveal or preview them before confirming."
        }
        if review > 0 {
            return language.isChinese
                ? "\(recommended) 个项目推荐清理，\(review) 个项目建议先确认。"
                : "\(recommended) item(s) are recommended, \(review) item(s) should be reviewed first."
        }
        return language.isChinese
            ? "列表中的项目都适合清理，但仍只会在你确认后移到废纸篓。"
            : "All listed items are good cleanup candidates, but they will still only be moved to Trash after confirmation."
    }

    private var moveButtonTitle: String {
        language.isChinese
            ? "移到废纸篓（\(selectedItemIDs.count)）"
            : "Move Selected to Trash (\(selectedItemIDs.count))"
    }

    private func footerMessage(hasCautionItems: Bool) -> String {
        if hasCautionItems {
            return language.isChinese
                ? "包含谨慎项。建议先使用推荐筛选，或逐项确认后再移到废纸篓。"
                : "Caution items are included. Use a recommended option or review each item before moving to Trash."
        }
        return language.isChinese
            ? "项目只会移到废纸篓。MACleaner 永远不会永久删除文件。"
            : "Items are moved to Trash only. MACleaner never permanently deletes files."
    }

    private func select(levels: Set<CleaningRecommendationLevel>) {
        selectedItemIDs = Set(
            preview.items
                .filter { levels.contains(CleaningRecommendationEngine.recommendation(for: $0).level) }
                .map(\.id)
        )
    }
}

private struct RecommendationBadge: View {
    let level: CleaningRecommendationLevel
    let count: Int
    let detail: String
    let language: AppLanguage

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: level.systemImage)
                .foregroundStyle(level.color)
            VStack(alignment: .leading, spacing: 1) {
                Text("\(count) \(level.title(language))")
                    .font(.caption.weight(.semibold))
                Text(detail)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(9)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
    }
}
