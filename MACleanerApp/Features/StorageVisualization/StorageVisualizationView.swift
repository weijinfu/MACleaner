import MACleanerCore
import SwiftUI

struct StorageVisualizationView: View {
    @Environment(\.appDependencies) private var dependencies

    var body: some View {
        StorageVisualizationContent(viewModel: StorageVisualizationViewModel(dependencies: dependencies))
    }
}

private struct StorageVisualizationContent: View {
    @State var viewModel: StorageVisualizationViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            FeatureControlStrip {
                MetricCardView(title: "Root", value: viewModel.rootNode?.name ?? "None", systemImage: "folder")
                MetricCardView(title: "Allocated", value: AppFormatters.bytes(viewModel.rootNode?.allocatedSize ?? 0), systemImage: "internaldrive")
                MetricCardView(title: "Items", value: "\(viewModel.progress.processedItemCount)", systemImage: "square.grid.3x3")
            } actions: {
                Button("Choose Folder") {
                    viewModel.chooseAndScan()
                }
                .keyboardShortcut("o", modifiers: [.command])
                .help("Choose a folder to visualize")
                Button("Cancel") {
                    viewModel.cancel()
                }
                .disabled(!viewModel.isScanning)
                .keyboardShortcut(.cancelAction)
                .help("Cancel storage visualization scan")
            }

            if viewModel.isScanning {
                ScanProgressView(title: "Building storage visualization", progress: viewModel.progress, cancel: viewModel.cancel)
            }

            if let rootNode = viewModel.rootNode {
                HStack(alignment: .top, spacing: 16) {
                    TreemapView(nodes: Array(rootNode.children.prefix(12)))
                        .frame(minHeight: 360)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Largest Items")
                            .font(.headline)
                        ForEach(rootNode.children.prefix(10)) { node in
                            HStack {
                                Label(node.name, systemImage: node.isDirectory ? "folder" : "doc")
                                    .lineLimit(1)
                                Spacer()
                                Text(AppFormatters.bytes(node.allocatedSize))
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .padding(14)
                    .frame(width: 300, alignment: .topLeading)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                }
            } else if !viewModel.isScanning {
                EmptyStateView(
                    title: "Choose a folder to visualize",
                    message: "A treemap shows the largest storage consumers as proportional rectangles.",
                    systemImage: "square.grid.3x3.topleft.filled"
                )
            }
        }
        .onDisappear(perform: viewModel.cancel)
    }
}

private struct TreemapView: View {
    let nodes: [DiskUsageNode]

    var body: some View {
        GeometryReader { proxy in
            let rects = TreemapLayout.rects(for: nodes, in: CGRect(origin: .zero, size: proxy.size))
            ZStack(alignment: .topLeading) {
                ForEach(Array(zip(nodes, rects)), id: \.0.id) { node, rect in
                    TreemapCell(node: node)
                        .frame(width: max(0, rect.width - 4), height: max(0, rect.height - 4))
                        .position(x: rect.midX, y: rect.midY)
                }
            }
        }
    }
}

private struct TreemapCell: View {
    let node: DiskUsageNode

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(node.name)
                .font(.caption.weight(.semibold))
                .lineLimit(2)
            Text(AppFormatters.bytes(node.allocatedSize))
                .font(.caption2)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.accentColor.opacity(0.14), in: RoundedRectangle(cornerRadius: 6))
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .strokeBorder(Color.accentColor.opacity(0.24))
        )
    }
}

private enum TreemapLayout {
    static func rects(for nodes: [DiskUsageNode], in rect: CGRect) -> [CGRect] {
        let total = nodes.reduce(Int64(0)) { $0 + max(1, $1.allocatedSize) }
        guard total > 0, !nodes.isEmpty else { return [] }
        return split(nodes: nodes, total: total, rect: rect, horizontal: rect.width >= rect.height)
    }

    private static func split(nodes: [DiskUsageNode], total: Int64, rect: CGRect, horizontal: Bool) -> [CGRect] {
        guard let first = nodes.first else { return [] }
        guard nodes.count > 1 else { return [rect] }

        let firstSize = max(1, first.allocatedSize)
        let ratio = CGFloat(firstSize) / CGFloat(total)
        let firstRect: CGRect
        let remainderRect: CGRect

        if horizontal {
            let width = rect.width * ratio
            firstRect = CGRect(x: rect.minX, y: rect.minY, width: width, height: rect.height)
            remainderRect = CGRect(x: rect.minX + width, y: rect.minY, width: rect.width - width, height: rect.height)
        } else {
            let height = rect.height * ratio
            firstRect = CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: height)
            remainderRect = CGRect(x: rect.minX, y: rect.minY + height, width: rect.width, height: rect.height - height)
        }

        return [firstRect] + split(nodes: Array(nodes.dropFirst()), total: total - firstSize, rect: remainderRect, horizontal: !horizontal)
    }
}
