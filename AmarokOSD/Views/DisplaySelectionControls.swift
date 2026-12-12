import SwiftUI

struct DisplaySelectionControls: View {
    let store: DisplayStore
    let onSelect: @MainActor @Sendable (String?) -> Void
    let onRefresh: () -> Void
    @State private var showDisplayPicker = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var pickerShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 10, style: .continuous)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("显示器")
                    .font(.title3.bold())
                Spacer()
                DisplayRefreshButton(
                    isRefreshing: store.isRefreshing,
                    action: onRefresh
                )
            }

            Button {
                showDisplayPicker.toggle()
            } label: {
                DisplayPickerTrigger(
                    title: store.selectedDisplay?.name ?? "选择显示器",
                    shape: pickerShape,
                    isDisabled: store.isRefreshing
                )
            }
            .buttonStyle(.plain)
            .disabled(store.isRefreshing)
            .frame(maxWidth: .infinity, alignment: .leading)
            .liquidGlass(in: pickerShape, interactive: true, fallback: AnyShapeStyle(.thinMaterial))
            .opacity(store.isRefreshing ? 0.6 : 1)
            .help(store.selectedDisplay?.name ?? "选择显示器")
            .accessibilityLabel("选择显示器")
            .accessibilityValue(store.selectedDisplay?.name ?? "")
            .accessibilityIdentifier("display-picker")
            .popover(isPresented: $showDisplayPicker, arrowEdge: .bottom) {
                DisplayPickerPopover(
                    displays: store.displays,
                    selectedID: store.selectedID,
                    onSelect: { id in
                        showDisplayPicker = false
                        onSelect(id)
                    }
                )
            }

            DisplayDiscoveryStatus(store: store)
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.16), value: store.isRefreshing)
    }
}

private struct DisplayPickerPopover: View {
    let displays: [AgonDisplay]
    let selectedID: String?
    let onSelect: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            ForEach(displays) { display in
                DisplayPickerOptionRow(
                    display: display,
                    isSelected: display.id == selectedID,
                    action: { onSelect(display.id) }
                )
            }
        }
        .padding(8)
        .frame(minWidth: 232, alignment: .leading)
    }
}

private struct DisplayPickerOptionRow: View {
    let display: AgonDisplay
    let isSelected: Bool
    let action: () -> Void
    @State private var isHovering = false
    @Environment(\.colorScheme) private var colorScheme

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 8, style: .continuous)
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: "display")
                    .font(.system(size: 13, weight: isSelected ? .semibold : .medium))
                    .foregroundStyle(isSelected ? Color.accentColor : Color.secondary)
                    .frame(width: 18)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 1) {
                    Text(display.name)
                        .font(.callout.weight(isSelected ? .semibold : .regular))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    Text("型号 \(display.modelLabel) · 序列号 \(display.serialNumber)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                        .lineLimit(1)
                }

                Spacer(minLength: 8)

                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color.accentColor)
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                if isSelected || isHovering {
                    shape.fill(
                        Color.primary.opacity(
                            isSelected
                                ? (colorScheme == .dark ? 0.12 : 0.08)
                                : (colorScheme == .dark ? 0.06 : 0.04)
                        )
                    )
                }
            }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(display.name)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("display-option-\(display.id)")
    }
}

private struct DisplayRefreshButton: View {
    let isRefreshing: Bool
    let action: () -> Void
    @State private var isHovering = false
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Button(action: action) {
            Image(systemName: "arrow.clockwise")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(isHovering && !isRefreshing ? .primary : .secondary)
                .frame(width: 26, height: 26)
                .background(
                    Color.primary.opacity(
                        isHovering && !isRefreshing
                            ? (colorScheme == .dark ? 0.10 : 0.07)
                            : 0
                    ),
                    in: Circle()
                )
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .opacity(isRefreshing ? 0.45 : 1)
        .disabled(isRefreshing)
        .help("刷新显示器")
        .accessibilityLabel("刷新显示器")
        .accessibilityIdentifier("display-refresh")
        .onHover { isHovering = $0 }
    }
}

private struct DisplayPickerTrigger: View {
    let title: String
    let shape: RoundedRectangle
    let isDisabled: Bool
    @State private var isHovering = false
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "display")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.secondary)
                .frame(width: 18)
                .accessibilityHidden(true)

            Text(title)
                .font(.callout.weight(.medium))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .truncationMode(.tail)

            Spacer(minLength: 4)

            Image(systemName: "chevron.up.chevron.down")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(shape)
        .overlay {
            if isHovering && !isDisabled {
                shape
                    .fill(Color.primary.opacity(colorScheme == .dark ? 0.05 : 0.04))
                    .allowsHitTesting(false)
            }
        }
        .onHover { isHovering = $0 }
    }
}

#if DEBUG
#Preview {
    let store = DisplayStore()
    store.displays = [
        AgonDisplay(
            id: "1",
            name: "Simulated Display",
            location: "IOService:/simulation/display-1",
            vendorID: 0x1234,
            modelID: 0x5678,
            serialNumber: 42
        )
    ]
    store.selectedID = "1"
    return DisplaySelectionControls(store: store, onSelect: { _ in }, onRefresh: {})
        .frame(width: 240)
        .padding()
}
#endif
