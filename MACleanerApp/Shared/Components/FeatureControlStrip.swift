import SwiftUI

struct FeatureControlStrip<Metrics: View, Actions: View>: View {
    @AppStorage("app.language") private var languageRawValue = AppLanguage.english.rawValue
    @State private var clickFeedbackID = UUID()
    @State private var isShowingClickFeedback = false

    private let metrics: Metrics
    private let actions: Actions

    init(
        @ViewBuilder metrics: () -> Metrics,
        @ViewBuilder actions: () -> Actions
    ) {
        self.metrics = metrics()
        self.actions = actions()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 190), spacing: 12)], spacing: 12) {
                metrics
            }

            HStack(spacing: 10) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        actions
                    }
                    .padding(.vertical, 1)
                    .contentShape(Rectangle())
                    .simultaneousGesture(
                        TapGesture().onEnded {
                            showClickFeedback()
                        }
                    )
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
                .buttonStyle(GlassButtonStyle())

                if isShowingClickFeedback {
                    Label(feedbackText, systemImage: "checkmark.circle.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.green)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.thinMaterial, in: Capsule())
                        .transition(.opacity.combined(with: .scale(scale: 0.96)))
                }
            }
        }
    }

    private var feedbackText: String {
        AppLanguage.from(languageRawValue).isChinese ? "已收到点击" : "Click received"
    }

    private func showClickFeedback() {
        let id = UUID()
        clickFeedbackID = id

        withAnimation(.easeOut(duration: 0.12)) {
            isShowingClickFeedback = true
        }

        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 900_000_000)
            guard clickFeedbackID == id else { return }
            withAnimation(.easeOut(duration: 0.18)) {
                isShowingClickFeedback = false
            }
        }
    }
}
