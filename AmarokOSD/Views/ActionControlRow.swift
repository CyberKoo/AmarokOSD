import AppKit
import SwiftUI

struct ActionControlRow: View {
    let action: AgonAction
    let isTriggering: Bool
    let isDisabled: Bool
    let onTrigger: (Bool) -> Void

    @State private var isHovering = false
    @State private var showConfirmation = false

    var body: some View {
        HStack(spacing: 12) {
            titleLabel
            Spacer(minLength: 12)
            triggerButton
        }
        .padding(.horizontal, AppTheme.cardPadding)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(isHovering ? Color.primary.opacity(0.025) : Color.clear)
        .onHover { isHovering = $0 }
        .contextMenu {
            Button("复制 DDC 地址（\(action.address)）", systemImage: "doc.on.doc") {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(action.address, forType: .string)
            }
        }
        .alert(action.confirmationTitle, isPresented: $showConfirmation) {
            Button("取消", role: .cancel) {}
            Button(action.confirmButtonTitle, role: .destructive) {
                onTrigger(true)
            }
        } message: {
            Text(action.confirmationMessage)
        }
    }

    private var titleLabel: some View {
        HStack(spacing: 10) {
            Image(systemName: action.iconName)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.secondary)
                .frame(width: 20, height: 20)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(action.title)
                        .font(.body.weight(.medium))
                        .lineLimit(1)
                    if action.requiresConfirmation {
                        Image(systemName: "exclamationmark.shield")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .help(action.confirmationMessage)
                    }
                }
                Text(action.subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("DDC \(action.address)")
                    .font(.caption2.monospaced())
                    .foregroundStyle(.tertiary)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text(action.title))
        .accessibilityValue(Text("DDC \(action.address)"))
        .accessibilityIdentifier("action-row-\(action.name)")
    }

    @ViewBuilder
    private var triggerButton: some View {
        if isTriggering {
            HStack(spacing: 6) {
                ProgressView()
                    .controlSize(.small)
                Text("正在执行…")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        } else {
            Button(action.buttonTitle, systemImage: action.iconName, action: requestTrigger)
                .liquidGlassButtonStyle(prominent: true)
                .controlSize(.regular)
                .disabled(isDisabled)
                .accessibilityIdentifier("action-trigger-\(action.name)")
        }
    }

    private func requestTrigger() {
        if action.requiresConfirmation {
            showConfirmation = true
        } else {
            onTrigger(false)
        }
    }
}

#if DEBUG
#Preview {
    SettingsCard(title: "面板操作") {
        ActionControlRow(
            action: AgonAction(name: "pixel-refresh", address: "e2:a0:36", value: 1),
            isTriggering: false,
            isDisabled: false,
            onTrigger: { _ in }
        )
    }
    .frame(width: 580)
    .padding()
    .background(AppTheme.pageBackground)
}
#endif
