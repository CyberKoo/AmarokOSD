import SwiftUI

struct ToggleFeatureControl: View {
    let feature: AgonFeature
    @Binding var value: UInt16
    let isDisabled: Bool

    private var isOn: Binding<Bool> {
        Binding(
            get: { value == 1 },
            set: { value = $0 ? 1 : 0 }
        )
    }

    var body: some View {
        HStack(spacing: 10) {
            Text(value == 1 ? "开启" : "关闭")
                .font(.callout)
                .foregroundStyle(.secondary)
            Toggle(feature.title, isOn: isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.regular)
                .disabled(isDisabled)
                .accessibilityLabel(Text(feature.title))
                .accessibilityIdentifier("feature-toggle-\(feature.name)")
        }
    }
}

#if DEBUG
#Preview {
    @Previewable @State var value: UInt16 = 1
    ToggleFeatureControl(
        feature: SimulatedValueFactory.makeFeatures()[3],
        value: $value,
        isDisabled: false
    )
    .padding()
}
#endif
