import AppKit
import SwiftUI

struct FeatureControlRow: View {
    let feature: AgonFeature
    let state: AgonFeatureState
    let draftValue: UInt16?
    let isDirty: Bool
    let isReading: Bool
    let isWriting: Bool
    let isAnyWriteInFlight: Bool
    let onDraftChange: (UInt16) -> Void
    let onRead: () -> Void
    let onReset: () -> Void

    @State private var isHovering = false

    private var isDisabled: Bool {
        isReading || isWriting || isAnyWriteInFlight
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            switch state {
            case .ready(let value):
                readyContent(for: value)
            case .failed(let message):
                failedContent(message: message)
            case .loading:
                loadingContent
            case .idle, .unsupported:
                EmptyView()
            }
        }
        .padding(.horizontal, AppTheme.cardPadding)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(isHovering ? Color.primary.opacity(0.025) : Color.clear)
        .overlay(alignment: .leading) {
            if isDirty {
                Capsule()
                    .fill(Color.accentColor)
                    .frame(width: 3)
                    .padding(.vertical, 10)
                    .padding(.leading, 4)
                    .allowsHitTesting(false)
            }
        }
        .onHover { isHovering = $0 }
        .contextMenu {
            Button("重新读取", systemImage: "arrow.clockwise", action: onRead)
                .disabled(isDisabled)
            if isDirty {
                Button("还原此项更改", systemImage: "arrow.uturn.backward", action: onReset)
                    .disabled(isDisabled)
            }
            Divider()
            Button("复制 DDC 地址（\(feature.address)）", systemImage: "doc.on.doc") {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(feature.address, forType: .string)
            }
        }
    }

    @ViewBuilder
    private func readyContent(for value: AgonValue) -> some View {
        let binding = Binding<UInt16>(
            get: { draftValue ?? value.current },
            set: { onDraftChange($0) }
        )
        let style = feature.controlStyle(for: value)

        switch style {
        case .toggle:
            HStack(spacing: 12) {
                titleLabel
                Spacer(minLength: 12)
                ToggleFeatureControl(feature: feature, value: binding, isDisabled: isDisabled)
                readActionButton
            }
        case .menu(let values, let sourceNote):
            HStack(spacing: 12) {
                titleLabel
                Spacer(minLength: 12)
                MenuFeatureControl(
                    feature: feature,
                    namedValues: values,
                    selection: binding,
                    isDisabled: isDisabled
                )
                readActionButton
            }
            metadataNotes(values: values, current: value.current, sourceNote: sourceNote)
        case .slider(let maximum):
            HStack(spacing: 12) {
                titleLabel
                Spacer(minLength: 12)
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text("\(binding.wrappedValue)")
                        .font(.body.monospacedDigit().weight(.semibold))
                        .foregroundStyle(isDirty ? Color.accentColor : .primary)
                    Text("/ \(maximum)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel(Text("\(feature.title)数值"))
                .accessibilityValue(Text("\(binding.wrappedValue) / \(maximum)"))
                .accessibilityIdentifier("feature-value-text-\(feature.name)")
                readActionButton
            }
            SliderFeatureControl(
                feature: feature,
                maximum: maximum,
                value: binding,
                isDisabled: isDisabled
            )
        case .segmented(let values, let sourceNote):
            HStack(spacing: 12) {
                titleLabel
                Spacer(minLength: 12)
                readActionButton
            }
            SegmentedFeatureControl(
                feature: feature,
                namedValues: values,
                selection: binding,
                isDisabled: isDisabled
            )
            metadataNotes(values: values, current: value.current, sourceNote: sourceNote)
        case .optionGrid(let values, let sourceNote):
            HStack(spacing: 12) {
                titleLabel
                Spacer(minLength: 12)
                Text(value.displayText(for: feature))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                readActionButton
            }
            OptionGridFeatureControl(
                namedValues: values,
                selection: binding,
                isDisabled: isDisabled
            )
            metadataNotes(values: values, current: value.current, sourceNote: sourceNote)
        case .empty(let message):
            HStack(spacing: 12) {
                titleLabel
                Spacer(minLength: 12)
                Text(message)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                readActionButton
            }
        }
    }

    private func failedContent(message: String) -> some View {
        HStack(spacing: 12) {
            titleLabel
            Spacer(minLength: 12)
            Label(message, systemImage: "exclamationmark.triangle.fill")
                .font(.caption)
                .foregroundStyle(.orange)
                .lineLimit(1)
                .help(message)
            Button("重试", systemImage: "arrow.clockwise", action: onRead)
                .liquidGlassButtonStyle()
                .controlSize(.small)
                .disabled(isDisabled)
                .accessibilityIdentifier("feature-read-\(feature.name)")
        }
    }

    private var loadingContent: some View {
        HStack(spacing: 12) {
            titleLabel
            Spacer(minLength: 12)
            ProgressView()
                .controlSize(.small)
            Text("正在读取…")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var titleLabel: some View {
        HStack(spacing: 10) {
            ZStack {
                if let axisTint = feature.colorAxisTint {
                    Circle()
                        .fill(axisTint)
                        .frame(width: 10, height: 10)
                } else {
                    Image(systemName: feature.iconName)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 20, height: 20)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(feature.title)
                        .font(.body.weight(.medium))
                        .lineLimit(1)
                    if feature.requiresWriteConfirmation {
                        Image(systemName: "exclamationmark.shield")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .help("修改此设置可能中断画面或启动面板维护，应用前会再次确认")
                    }
                }
                Text("DDC \(feature.address)")
                    .font(.caption2.monospaced())
                    .foregroundStyle(.tertiary)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text(feature.title))
        .accessibilityValue(Text("DDC \(feature.address)"))
        .accessibilityIdentifier("feature-row-\(feature.name)")
    }

    @ViewBuilder
    private var readActionButton: some View {
        if isReading || isWriting {
            ProgressView()
                .controlSize(.small)
                .frame(width: 26, height: 26)
        } else {
            Button(action: onRead) {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
                    .frame(width: 26, height: 26)
                    .background(
                        Color.primary.opacity(isHovering ? 0.08 : 0.0),
                        in: Circle()
                    )
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .opacity(isHovering ? 1 : 0.55)
            .disabled(isDisabled)
            .help("重新读取 \(feature.title)")
            .accessibilityLabel(Text("重新读取\(feature.title)"))
            .accessibilityIdentifier("feature-read-\(feature.name)")
        }
    }

    @ViewBuilder
    private func metadataNotes(values: [AgonNamedValue], current: UInt16, sourceNote: String?) -> some View {
        if let sourceNote {
            Label(sourceNote, systemImage: "info.circle")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        if !values.isEmpty && !values.contains(where: { $0.value == current }) {
            Label("当前值 \(current) 不在已知命名值中，可重新读取确认。", systemImage: "info.circle")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

#if DEBUG
#Preview {
    let features = SimulatedValueFactory.makeFeatures()
    SettingsCard(title: "画面") {
        FeatureControlRow(
            feature: features[0],
            state: .ready(AgonValue(current: 25, maximum: 100)),
            draftValue: 40,
            isDirty: true,
            isReading: false,
            isWriting: false,
            isAnyWriteInFlight: false,
            onDraftChange: { _ in },
            onRead: {},
            onReset: {}
        )
        Divider().opacity(0.45)
        FeatureControlRow(
            feature: features[3],
            state: .ready(AgonValue(current: 0, maximum: 1)),
            draftValue: nil,
            isDirty: false,
            isReading: false,
            isWriting: false,
            isAnyWriteInFlight: false,
            onDraftChange: { _ in },
            onRead: {},
            onReset: {}
        )
    }
    .frame(width: 580)
    .padding()
    .background(AppTheme.pageBackground)
}
#endif
