import MACleanerCore
import SwiftUI

struct DashboardView: View {
    let navigate: (CleanerFeature) -> Void

    init(navigate: @escaping (CleanerFeature) -> Void = { _ in }) {
        self.navigate = navigate
    }

    var body: some View {
        DashboardContent(navigate: navigate)
    }
}

private struct DashboardContent: View {
    @Environment(AppState.self) private var appState
    @AppStorage("app.language") private var languageRawValue = AppLanguage.english.rawValue
    @State private var diskCapacity: DiskCapacitySnapshot?

    let navigate: (CleanerFeature) -> Void

    private var language: AppLanguage {
        AppLanguage.from(languageRawValue)
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    hero
                    metricRow
                    primaryGrid
                    secondaryGrid
                }
                .padding(.horizontal, 22)
                .padding(.top, 20)
                .padding(.bottom, 18)
            }
            .overlay(alignment: .top) {
                if appState.isRunningSmartOverviewScan {
                    dashboardLoadingStatus
                        .padding(.top, 74)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }

            statusBar
        }
        .task {
            diskCapacity = await DiskCapacitySnapshot.load()
        }
    }

    private var hero: some View {
        HStack(alignment: .center, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text(language.isChinese ? "欢迎回来！" : "Welcome back!")
                    .font(.system(size: 26, weight: .bold))
                Text(language.isChinese ? "保持 Mac 干净、快速，并在清理前确认每一步。" : "Keep your Mac clean, fast and healthy.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                appState.runSmartOverviewScan()
            } label: {
                HStack(spacing: 9) {
                    if appState.isRunningSmartOverviewScan {
                        ProgressView()
                            .controlSize(.small)
                            .tint(.white)
                    } else {
                        Image(systemName: "sparkles")
                            .font(.system(size: 14, weight: .bold))
                    }
                    Text(appState.isRunningSmartOverviewScan ? (language.isChinese ? "正在扫描" : "Scanning") : (language.isChinese ? "开始智能扫描" : "Start Smart Scan"))
                }
                .lineLimit(1)
            }
            .buttonStyle(PrimaryGradientButtonStyle())
            .disabled(appState.isRunningSmartOverviewScan)
            .keyboardShortcut("r", modifiers: [.command])
            .help(language.isChinese ? "刷新系统概览" : "Refresh the system overview")
        }
        .padding(.top, 2)
    }

    private var dashboardLoadingStatus: some View {
        HStack(spacing: 12) {
            ProgressView()
                .controlSize(.small)
                .tint(.white)
            VStack(alignment: .leading, spacing: 2) {
                Text(language.isChinese ? "正在更新系统概览" : "Updating system overview")
                    .font(.headline)
                Text(language.isChinese ? "正在检查应用、缓存、启动项和权限状态。" : "Checking apps, caches, startup items and permission status.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.white.opacity(0.18), lineWidth: 1)
        }
        .shadow(color: Color.black.opacity(0.34), radius: 20, x: 0, y: 10)
    }

    private var metricRow: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(minimum: 170), spacing: 12), count: 4),
            spacing: 12
        ) {
            PosterMetricCard(
                title: language.isChinese ? "可用空间" : "Available Space",
                value: diskCapacity.map { AppFormatters.bytes($0.availableBytes) } ?? "--",
                detail: diskCapacity.map { "\(language.isChinese ? "总容量" : "of") \(AppFormatters.bytes($0.totalBytes))" } ?? (language.isChinese ? "正在读取" : "Reading"),
                status: diskCapacity.map { $0.usedFraction.formatted(.percent.precision(.fractionLength(0))) } ?? nil,
                systemImage: "internaldrive.fill",
                gradient: MACleanerTheme.accentGradient,
                showsProgress: true,
                progress: diskCapacity?.usedFraction ?? 0
            ) {
                navigate(.diskAnalyzer)
            }

            PosterMetricCard(
                title: language.isChinese ? "发现垃圾" : "Junk Found",
                value: AppFormatters.bytes(appState.dashboardSummary?.cacheReclaimableSize ?? appState.cachedCacheItems.reduce(0) { $0 + $1.size }),
                detail: language.isChinese ? "可清理" : "Cleanable",
                detailColor: Color(red: 0.31, green: 0.90, blue: 0.48),
                systemImage: "trash.fill",
                gradient: MACleanerTheme.successGradient,
                actionTitle: language.isChinese ? "查看" : "Review"
            ) {
                navigate(.cacheCleaner)
            }

            PosterMetricCard(
                title: language.isChinese ? "大文件" : "Large Files",
                value: language.isChinese ? "待扫描" : "Ready",
                detail: language.isChinese ? "100 MB 默认阈值" : "100 MB default",
                detailColor: Color(red: 1.00, green: 0.75, blue: 0.24),
                systemImage: "doc.text.fill",
                gradient: MACleanerTheme.warningGradient,
                actionTitle: language.isChinese ? "查看" : "Review"
            ) {
                navigate(.largeFileScanner)
            }

            PosterMetricCard(
                title: language.isChinese ? "重复文件" : "Duplicates",
                value: language.isChinese ? "待扫描" : "Ready",
                detail: language.isChinese ? "大小、SHA256、字节比较" : "Size, SHA256, byte compare",
                detailColor: Color(red: 0.80, green: 0.62, blue: 1.00),
                systemImage: "square.stack.3d.up.fill",
                gradient: MACleanerTheme.purpleGradient,
                actionTitle: language.isChinese ? "查看" : "Review"
            ) {
                navigate(.duplicateFinder)
            }
        }
    }

    private var primaryGrid: some View {
        LazyVGrid(columns: twoColumns, spacing: 14) {
            storageOverviewPanel
            largeFilesPanel
        }
    }

    private var secondaryGrid: some View {
        LazyVGrid(columns: twoColumns, spacing: 14) {
            duplicateFilesPanel
            recommendationPanel
        }
    }

    private var twoColumns: [GridItem] {
        [
            GridItem(.flexible(minimum: 360), spacing: 14),
            GridItem(.flexible(minimum: 360), spacing: 14)
        ]
    }

    private var storageOverviewPanel: some View {
        PosterDashboardPanel {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(language.isChinese ? "存储概览" : "Storage Overview")
                        .font(.headline)
                    Text(diskCapacity?.volumeName ?? (language.isChinese ? "当前磁盘" : "Current volume"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }

            HStack(spacing: 26) {
                DashboardDiskUsageChart(
                    usedFraction: diskCapacity?.usedFraction ?? 0,
                    centerTitle: diskCapacity.map { AppFormatters.bytes($0.usedBytes) } ?? "--",
                    centerSubtitle: language.isChinese ? "已使用" : "Used"
                )
                .frame(width: 164, height: 164)

                VStack(alignment: .leading, spacing: 12) {
                    DashboardDiskLegendRow(
                        title: language.isChinese ? "已用空间" : "Used Space",
                        value: diskCapacity.map { AppFormatters.bytes($0.usedBytes) } ?? "--",
                        color: Color(red: 0.30, green: 0.58, blue: 1.00)
                    )
                    DashboardDiskLegendRow(
                        title: language.isChinese ? "可用空间" : "Available",
                        value: diskCapacity.map { AppFormatters.bytes($0.availableBytes) } ?? "--",
                        color: Color(red: 0.24, green: 0.82, blue: 0.45)
                    )
                    DashboardDiskLegendRow(
                        title: language.isChinese ? "总容量" : "Total Capacity",
                        value: diskCapacity.map { AppFormatters.bytes($0.totalBytes) } ?? "--",
                        color: .secondary
                    )
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button {
                navigate(.diskAnalyzer)
            } label: {
                Text(language.isChinese ? "查看磁盘分析" : "View Disk Analyzer")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(GlassButtonStyle())
        }
    }

    private var largeFilesPanel: some View {
        PosterDashboardPanel {
            panelHeader(
                title: language.isChinese ? "大文件" : "Large Files",
                actionTitle: language.isChinese ? "全部查看" : "See All",
                target: .largeFileScanner
            )

            VStack(spacing: 10) {
                PosterListRow(
                    systemImage: "doc.text.magnifyingglass",
                    title: language.isChinese ? "扫描 100 MB 以上文件" : "Find files over 100 MB",
                    subtitle: language.isChinese ? "按需扫描，先预览再移动到废纸篓" : "Scan on demand, preview before Trash",
                    value: language.isChinese ? "安全" : "Safe",
                    tint: Color(red: 0.38, green: 0.65, blue: 1.00)
                )
                PosterListRow(
                    systemImage: "externaldrive.fill",
                    title: language.isChinese ? "支持任意文件夹" : "Scan any folder",
                    subtitle: language.isChinese ? "递归扫描支持取消和增量结果" : "Recursive, cancellable and incremental",
                    value: language.isChinese ? "快速" : "Fast",
                    tint: Color(red: 1.00, green: 0.70, blue: 0.24)
                )
                PosterListRow(
                    systemImage: "trash.fill",
                    title: language.isChinese ? "仅移到废纸篓" : "Trash only",
                    subtitle: language.isChinese ? "不会永久删除文件" : "Files are never permanently deleted",
                    value: language.isChinese ? "可恢复" : "Recoverable",
                    tint: Color(red: 0.35, green: 0.86, blue: 0.46)
                )
            }

            Button {
                navigate(.largeFileScanner)
            } label: {
                Text(language.isChinese ? "查看大文件" : "Review Large Files")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(GlassButtonStyle())
        }
    }

    private var duplicateFilesPanel: some View {
        PosterDashboardPanel {
            panelHeader(
                title: language.isChinese ? "重复文件" : "Duplicate Files",
                actionTitle: language.isChinese ? "全部查看" : "See All",
                target: .duplicateFinder
            )

            VStack(spacing: 9) {
                DuplicatePipelineRow(
                    title: language.isChinese ? "按文件大小分组" : "Group by file size",
                    tag: language.isChinese ? "第一步" : "Step 1"
                )
                DuplicatePipelineRow(
                    title: language.isChinese ? "仅对候选组计算 SHA256" : "Hash candidate groups only",
                    tag: language.isChinese ? "第二步" : "Step 2"
                )
                DuplicatePipelineRow(
                    title: language.isChinese ? "字节比较确认重复项" : "Byte-compare matches",
                    tag: language.isChinese ? "第三步" : "Step 3"
                )
            }

            Button {
                navigate(.duplicateFinder)
            } label: {
                Text(language.isChinese ? "查看重复文件" : "Review Duplicates")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(GlassButtonStyle())
        }
    }

    private var recommendationPanel: some View {
        PosterDashboardPanel {
            Text(language.isChinese ? "智能建议" : "Smart Recommendations")
                .font(.headline)

            VStack(spacing: 9) {
                PosterRecommendationRow(
                    title: language.isChinese ? "清理系统缓存" : "Clean system junk",
                    detail: language.isChinese ? "优先处理可再生成的临时文件" : "Remove temporary files and system cache",
                    value: AppFormatters.bytes(appState.dashboardSummary?.cacheReclaimableSize ?? appState.cachedCacheItems.reduce(0) { $0 + $1.size }),
                    systemImage: "sparkles",
                    gradient: MACleanerTheme.accentGradient
                ) {
                    navigate(.cacheCleaner)
                }

                PosterRecommendationRow(
                    title: language.isChinese ? "移除 Xcode 派生数据" : "Remove Xcode derived data",
                    detail: language.isChinese ? "清理旧构建文件以释放空间" : "Save disk space by cleaning old build files",
                    value: language.isChinese ? "按需" : "On demand",
                    systemImage: "hammer.fill",
                    gradient: MACleanerTheme.warningGradient
                ) {
                    navigate(.developerCleanup)
                }

                PosterRecommendationRow(
                    title: language.isChinese ? "检查启动项" : "Audit startup items",
                    detail: language.isChinese ? "减少不必要的后台启动负载" : "Reduce unnecessary background launches",
                    value: "\(appState.dashboardSummary?.startupItemCount ?? appState.cachedStartupItems.count)",
                    systemImage: "power",
                    gradient: MACleanerTheme.successGradient
                ) {
                    navigate(.startupItems)
                }
            }
        }
    }

    private func panelHeader(title: String, actionTitle: String, target: CleanerFeature) -> some View {
        HStack {
            Text(title)
                .font(.headline)
            Spacer()
            Button(actionTitle) {
                navigate(target)
            }
            .font(.caption.weight(.medium))
            .buttonStyle(.plain)
            .foregroundStyle(Color(red: 0.42, green: 0.68, blue: 1.00))
        }
    }

    private var statusBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "shield.checkered")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 24, height: 24)
                .background(MACleanerTheme.successGradient, in: RoundedRectangle(cornerRadius: 7, style: .continuous))

            Text(language.isChinese ? "你的 Mac 处于安全清理模式" : "Your Mac is in safe cleaning mode")
                .font(.caption)

            Spacer()

            Text(appState.dashboardSummary == nil ? (language.isChinese ? "尚未扫描" : "Not scanned yet") : (language.isChinese ? "刚刚扫描" : "Last scan: just now"))
                .font(.caption)
                .foregroundStyle(.secondary)

            Button {
                appState.runSmartOverviewScan()
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 14, weight: .semibold))
            }
            .buttonStyle(.plain)
            .disabled(appState.isRunningSmartOverviewScan)
            .help(language.isChinese ? "刷新概览" : "Refresh overview")
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 12)
        .background(Color(red: 0.040, green: 0.080, blue: 0.120).opacity(0.82))
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.white.opacity(0.08))
                .frame(height: 1)
        }
    }
}

private struct PosterDashboardPanel<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 204, alignment: .topLeading)
        .background(Color.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
        }
        .shadow(color: Color.black.opacity(0.18), radius: 14, x: 0, y: 8)
    }
}

private struct PosterMetricCard: View {
    let title: String
    let value: String
    let detail: String
    var status: String?
    var detailColor: Color = .secondary
    let systemImage: String
    let gradient: LinearGradient
    var actionTitle: String?
    var showsProgress = false
    var progress = 0.0
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top, spacing: 12) {
                    GradientIconView(systemName: systemImage, gradient: gradient, size: 42)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                        Text(value)
                            .font(.title3.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.72)
                        Text(detail)
                            .font(.caption)
                            .foregroundStyle(detailColor)
                            .lineLimit(1)
                            .minimumScaleFactor(0.72)
                    }

                    Spacer(minLength: 0)
                }

                if showsProgress {
                    HStack(spacing: 8) {
                        GeometryReader { proxy in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(Color.white.opacity(0.08))
                                Capsule()
                                    .fill(MACleanerTheme.accentGradient)
                                    .frame(width: proxy.size.width * progress)
                            }
                        }
                        .frame(height: 8)

                        Text(status ?? "")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } else if let actionTitle {
                    Text(actionTitle)
                        .font(.caption.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7)
                        .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                        }
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 126, alignment: .topLeading)
            .background(Color.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
            }
        }
        .buttonStyle(PressFeedbackButtonStyle())
        .accessibilityElement(children: .combine)
    }
}

private struct PosterListRow: View {
    let systemImage: String
    let title: String
    let subtitle: String
    let value: String
    let tint: Color

    var body: some View {
        HStack(spacing: 11) {
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 24, height: 24)

            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.callout)
                    .lineLimit(1)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            Text(value)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }
}

private struct DuplicatePipelineRow: View {
    let title: String
    let tag: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "doc.on.doc.fill")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color(red: 0.75, green: 0.55, blue: 1.00))
                .frame(width: 22)

            Text(title)
                .font(.callout)
                .lineLimit(1)

            Spacer()

            Text(tag)
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        }
    }
}

private struct PosterRecommendationRow: View {
    let title: String
    let detail: String
    let value: String
    let systemImage: String
    let gradient: LinearGradient
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 11) {
                GradientIconView(systemName: systemImage, gradient: gradient, size: 34)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.callout.weight(.medium))
                        .lineLimit(1)
                    Text(detail)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer()

                Text(value)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PressFeedbackButtonStyle())
    }
}

private struct DashboardDiskUsageChart: View {
    let usedFraction: Double
    let centerTitle: String
    let centerSubtitle: String

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.10), lineWidth: 26)

            Circle()
                .trim(from: 0, to: max(0.002, usedFraction))
                .stroke(
                    AngularGradient(
                        colors: [
                            Color(red: 0.30, green: 0.58, blue: 1.00),
                            Color(red: 0.69, green: 0.36, blue: 1.00),
                            Color(red: 1.00, green: 0.63, blue: 0.18),
                            Color(red: 0.30, green: 0.58, blue: 1.00)
                        ],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 26, lineCap: .butt)
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: Color.blue.opacity(0.18), radius: 10, x: 0, y: 4)

            Circle()
                .trim(from: usedFraction, to: 1)
                .stroke(Color.green.opacity(0.52), style: StrokeStyle(lineWidth: 26, lineCap: .butt))
                .rotationEffect(.degrees(-90))

            VStack(spacing: 2) {
                Text(centerTitle)
                    .font(.headline.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.62)
                Text(centerSubtitle)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(centerSubtitle) \(centerTitle)")
    }
}

private struct DashboardDiskLegendRow: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        HStack(spacing: 9) {
            Circle()
                .fill(color)
                .frame(width: 9, height: 9)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.callout.weight(.semibold))
                    .lineLimit(1)
            }
        }
    }
}
