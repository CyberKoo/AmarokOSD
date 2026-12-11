import SwiftUI

struct DisplaySelectionControls: View {
    let store: DisplayStore
    let onSelect: @MainActor @Sendable (String?) -> Void
    let onRefresh: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var selection: Binding<String?> {
        Binding(
            get: { store.selectedID },
            set: { id in
                Task { @MainActor in onSelect(id) }
            }
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("显示器")
                    .font(.title3.bold())
                Spacer()
                Button("刷新显示器", systemImage: "arrow.clockwise", action: onRefresh)
                    .labelStyle(.iconOnly)
                    .liquidGlassButtonStyle()
                    .controlSize(.small)
                    .disabled(store.isRefreshing)
                    .help("刷新显示器")
                    .accessibilityIdentifier("display-refresh")
            }

            HStack(spacing: 8) {
                Picker(selection: selection) {
                    ForEach(store.displays) { display in
                        Label(display.name, systemImage: "display")
                            .tag(display.id as String?)
                            .accessibilityIdentifier("display-option-\(display.id)")
                    }
                } label: {
                    EmptyView()
                }
                .pickerStyle(.menu)
                .disabled(store.isRefreshing)
                .frame(maxWidth: .infinity, alignment: .leading)
                .help(store.selectedDisplay?.name ?? "选择显示器")
                .accessibilityLabel("选择显示器")
                .accessibilityIdentifier("display-picker")

                if let display = store.selectedDisplay {
                    DisplayInfoButton(display: display)
                }
            }

            DisplayDiscoveryStatus(store: store)
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.16), value: store.isRefreshing)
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
