import SwiftUI

struct OptionGridFeatureControl: View {
    let namedValues: [AgonNamedValue]
    @Binding var selection: UInt16
    let isDisabled: Bool

    var body: some View {
        gridContent
    }

    @ViewBuilder
    private var gridContent: some View {
        if #available(macOS 26.0, *) {
            GlassEffectContainer(spacing: 8) {
                grid
            }
        } else {
            grid
        }
    }

    private var grid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 122), spacing: 8)], spacing: 8) {
            ForEach(namedValues) { named in
                let isRawFallback = named.name == "\(named.value)"
                OptionChip(
                    title: isRawFallback ? "值 \(named.value)" : named.label,
                    iconName: iconName(for: named.name),
                    helpText: isRawFallback ? "设备能力值 \(named.value)" : "\(named.label)（值 \(named.value)）",
                    accessibilityValueText: "值 \(named.value)",
                    isSelected: selection == named.value,
                    action: { selection = named.value }
                )
                .disabled(isDisabled)
            }
        }
    }

    private func iconName(for name: String) -> String? {
        if name.hasPrefix("hdmi") || name.hasPrefix("dp") || name.hasPrefix("dvi") || name == "vga" {
            return "cable.connector"
        }
        if name.hasPrefix("usb-c") {
            return "bolt.horizontal.circle"
        }
        if name == "fps" { return "scope" }
        if name == "rts" { return "map" }
        if name == "racing" { return "flag.checkered" }
        if name == "rainbow" || name == "breathing" || name == "wave" { return "sparkles" }
        return nil
    }
}

#if DEBUG
#Preview {
    @Previewable @State var value: UInt16 = 2
    let feature = SimulatedValueFactory.makeFeatures()[8]
    ZStack {
        AmbientMeshBackground(category: .inputAndAudio)
        OptionGridFeatureControl(
            namedValues: feature.namedValues,
            selection: $value,
            isDisabled: false
        )
        .frame(width: 520)
        .padding(24)
    }
}
#endif
