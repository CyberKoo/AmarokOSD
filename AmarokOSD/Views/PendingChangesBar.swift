import SwiftUI

struct PendingChangesBar: View {
    let pendingChanges: [PendingFeatureChange]
    let isWriting: Bool
    let onReset: () -> Void
    let onApply: (Bool) -> Void

    @State private var showWriteConfirmation = false

    private var riskyTitles: [String] {
        pendingChanges
            .filter { $0.feature.requiresWriteConfirmation }
            .map(\.feature.title)
    }

    var body: some View {
        FloatingGlassBar {
            barContent
        }
        .alert("确认应用以下高风险设置？", isPresented: $showWriteConfirmation) {
            Button("取消", role: .cancel) {}
            Button("继续应用") {
                onApply(true)
            }
        } message: {
            Text("包含 \(riskyTitles.joined(separator: "、"))，此操作可能中断当前画面或启动面板维护流程，请确认显示器当前状态。")
        }
    }

    @ViewBuilder
    private var barContent: some View {
        if #available(macOS 26.0, *) {
            GlassEffectContainer(spacing: 10) {
                items
            }
        } else {
            items
        }
    }

    private var items: some View {
        HStack(spacing: 12) {
            if isWriting {
                ProgressView()
                    .controlSize(.small)
                Text("正在应用并验证设置…")
                    .font(.callout.weight(.medium))
            } else {
                HStack(spacing: 7) {
                    Circle()
                        .fill(Color.accentColor)
                        .frame(width: 7, height: 7)
                    Text("已修改 \(pendingChanges.count) 项")
                        .font(.callout.weight(.medium))
                        .monospacedDigit()
                        .foregroundStyle(.primary)
                }

                Button("重置", systemImage: "arrow.uturn.backward", action: onReset)
                    .liquidGlassButtonStyle()
                    .controlSize(.regular)
                    .help("放弃全部未应用的更改")
                    .accessibilityIdentifier("feature-reset")

                Button("应用设置", systemImage: "checkmark", action: requestApply)
                    .liquidGlassButtonStyle(prominent: true)
                    .controlSize(.regular)
                    .keyboardShortcut(.return, modifiers: .command)
                    .help("将修改写入显示器并验证回读（⌘↩）")
                    .accessibilityIdentifier("feature-apply")
            }
        }
    }

    private func requestApply() {
        if !riskyTitles.isEmpty {
            showWriteConfirmation = true
        } else {
            onApply(false)
        }
    }
}

#if DEBUG
#Preview {
    ZStack {
        AmbientMeshBackground(category: .gaming)
        PendingChangesBar(
            pendingChanges: [
                PendingFeatureChange(feature: SimulatedValueFactory.makeFeatures()[0], value: 45)
            ],
            isWriting: false,
            onReset: {},
            onApply: { _ in }
        )
        .padding(32)
    }
}
#endif
