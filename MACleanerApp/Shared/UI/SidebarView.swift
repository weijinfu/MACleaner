import MACleanerCore
import SwiftUI

struct SidebarView: View {
    @AppStorage("app.language") private var languageRawValue = AppLanguage.english.rawValue
    @State private var diskCapacity: DiskCapacitySnapshot?

    let features: [CleanerFeature]
    @Binding var selection: CleanerFeature?

    private var language: AppLanguage {
        AppLanguage.from(languageRawValue)
    }

    var body: some View {
        VStack(spacing: 0) {
            brandHeader

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    featureSection(
                        "",
                        features: features.filter { $0 == .dashboard }
                    )
                    featureSection(
                        AppText.cleaning(language),
                        features: features.filter { [.applicationUninstaller, .cacheCleaner, .developerCleanup, .packageCleanup].contains($0) }
                    )
                    featureSection(
                        AppText.storage(language),
                        features: features.filter { [.diskAnalyzer, .storageVisualization, .largeFileScanner, .duplicateFinder].contains($0) }
                    )
                    featureSection(
                        AppText.system(language),
                        features: features.filter { [.startupItems, .loginItems].contains($0) }
                    )
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 12)
            }

            SidebarStorageCard(
                diskCapacity: diskCapacity,
                language: language
            ) {
                selection = .diskAnalyzer
            }
            .padding(14)
        }
        .frame(minWidth: 224, idealWidth: 236, maxWidth: 248, maxHeight: .infinity)
        .background(MACleanerTheme.sidebarBackground)
        .overlay(alignment: .trailing) {
            Rectangle()
                .fill(Color.white.opacity(0.10))
                .frame(width: 1)
        }
        .task {
            diskCapacity = await DiskCapacitySnapshot.load()
        }
    }

    private var brandHeader: some View {
        HStack(spacing: 10) {
            MACleanerBrandIconView(size: 34)

            VStack(alignment: .leading, spacing: 2) {
                Text("MACleaner")
                    .font(.headline.weight(.bold))
                Text(language.isChinese ? "智能 Mac 清理工具" : "Smart Mac Cleaner")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            SettingsLink {
                Image(systemName: "gearshape")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 26, height: 26)
            }
            .buttonStyle(.plain)
            .help(AppText.settings(language))
        }
        .padding(.horizontal, 16)
        .padding(.top, 70)
        .padding(.bottom, 16)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func featureSection(_ title: String, features: [CleanerFeature]) -> some View {
        if !features.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                if !title.isEmpty {
                    Text(title)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                        .padding(.horizontal, 8)
                        .padding(.top, 2)
                }

                VStack(spacing: 3) {
                    ForEach(features) { feature in
                        SidebarFeatureRow(
                            feature: feature,
                            language: language,
                            isSelected: selection == feature
                        ) {
                            selection = feature
                        }
                    }
                }
            }
        }
    }
}

private struct SidebarFeatureRow: View {
    let feature: CleanerFeature
    let language: AppLanguage
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: feature.systemImageName)
                    .font(.system(size: 15, weight: .semibold))
                    .symbolRenderingMode(.monochrome)
                    .foregroundStyle(isSelected ? Color.white : feature.sidebarColor)
                    .frame(width: 22)

                Text(feature.sidebarTitle(language))
                    .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                    .foregroundStyle(isSelected ? Color.white : Color.white.opacity(0.86))
                    .lineLimit(1)

                Spacer()
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(MACleanerTheme.accentGradient)
                        .opacity(0.82)
                        .overlay {
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.16), lineWidth: 1)
                        }
                }
            }
            .contentShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
        }
        .buttonStyle(.plain)
        .help(feature.localizedSummary(language))
    }
}

private struct SidebarStorageCard: View {
    let diskCapacity: DiskCapacitySnapshot?
    let language: AppLanguage
    let action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 9) {
                Image(systemName: "internaldrive.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 28, height: 28)
                    .background(Color.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 7, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(diskCapacity?.volumeName ?? "Macintosh HD")
                        .font(.caption.weight(.semibold))
                        .lineLimit(1)
                    Text(capacityText)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                }
            }

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.08))
                    Capsule()
                        .fill(MACleanerTheme.successGradient)
                        .frame(width: proxy.size.width * (diskCapacity?.usedFraction ?? 0))
                }
            }
            .frame(height: 7)

            HStack {
                Text(percentText)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(language.isChinese ? "已用" : "Used")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Button(action: action) {
                Text(language.isChinese ? "管理存储" : "Manage Storage")
                    .font(.caption.weight(.semibold))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(GlassButtonStyle())
        }
        .glassPanel(cornerRadius: 12, padding: 10)
    }

    private var capacityText: String {
        guard let diskCapacity else {
            return language.isChinese ? "正在读取容量" : "Reading capacity"
        }
        return "\(AppFormatters.bytes(diskCapacity.availableBytes)) \(language.isChinese ? "可用，共" : "available of") \(AppFormatters.bytes(diskCapacity.totalBytes))"
    }

    private var percentText: String {
        guard let diskCapacity else { return "--" }
        return diskCapacity.usedFraction.formatted(.percent.precision(.fractionLength(0)))
    }
}

private extension CleanerFeature {
    func sidebarTitle(_ language: AppLanguage) -> String {
        if language.isChinese {
            return localizedTitle(language)
        }

        return switch self {
        case .applicationUninstaller:
            "Applications"
        case .largeFileScanner:
            "Large Files"
        case .duplicateFinder:
            "Duplicate Files"
        case .developerCleanup:
            "Developer Cleanup"
        case .packageCleanup:
            "Package Cleanup"
        case .storageVisualization:
            "Storage Visualization"
        default:
            localizedTitle(language)
        }
    }

    var sidebarColor: Color {
        switch self {
        case .dashboard:
            Color(red: 0.60, green: 0.55, blue: 1.00)
        case .applicationUninstaller:
            Color(red: 0.35, green: 0.62, blue: 1.00)
        case .cacheCleaner:
            Color(red: 0.31, green: 0.84, blue: 0.52)
        case .developerCleanup:
            Color(red: 0.35, green: 0.72, blue: 1.00)
        case .packageCleanup:
            Color(red: 0.76, green: 0.58, blue: 1.00)
        case .diskAnalyzer:
            Color(red: 0.36, green: 0.84, blue: 0.55)
        case .storageVisualization:
            Color(red: 0.56, green: 0.64, blue: 1.00)
        case .largeFileScanner:
            Color(red: 1.00, green: 0.75, blue: 0.25)
        case .duplicateFinder:
            Color(red: 0.78, green: 0.42, blue: 1.00)
        case .startupItems:
            Color(red: 1.00, green: 0.55, blue: 0.35)
        case .loginItems:
            Color(red: 0.45, green: 0.64, blue: 1.00)
        }
    }
}
