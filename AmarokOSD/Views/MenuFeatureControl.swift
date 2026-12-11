import SwiftUI

struct MenuFeatureControl: View {
    let feature: AgonFeature
    let namedValues: [AgonNamedValue]
    @Binding var selection: UInt16
    let isDisabled: Bool

    var body: some View {
        Picker(feature.title, selection: $selection) {
            ForEach(namedValues) { named in
                let label = named.name == "\(named.value)" ? "值 \(named.value)" : named.label
                Text(label)
                    .tag(named.value)
            }
        }
        .labelsHidden()
        .pickerStyle(.menu)
        .disabled(isDisabled)
        .frame(maxWidth: 220, alignment: .trailing)
        .accessibilityLabel(Text(feature.title))
        .accessibilityIdentifier("feature-menu-\(feature.name)")
    }
}

#if DEBUG
#Preview {
    @Previewable @State var value: UInt16 = 0
    let feature = SimulatedValueFactory.makeFeatures()[8]
    MenuFeatureControl(
        feature: feature,
        namedValues: feature.namedValues,
        selection: $value,
        isDisabled: false
    )
    .padding()
}
#endif
