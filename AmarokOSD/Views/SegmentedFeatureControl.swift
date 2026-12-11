import SwiftUI

struct SegmentedFeatureControl: View {
    let feature: AgonFeature
    let namedValues: [AgonNamedValue]
    @Binding var selection: UInt16
    let isDisabled: Bool

    @Namespace private var segmentNamespace
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast

    var body: some View {
        HStack(spacing: 3) {
            ForEach(namedValues) { named in
                let label = named.name == "\(named.value)" ? "值 \(named.value)" : named.label
                let isSelected = selection == named.value

                Button {
                    guard !isDisabled else { return }
                    withAnimation(reduceMotion ? nil : .spring(response: 0.28, dampingFraction: 0.84)) {
                        selection = named.value
                    }
                } label: {
                    Text(label)
                        .font(.callout.weight(isSelected ? .semibold : .regular))
                        .foregroundStyle(isSelected ? .primary : .secondary)
                        .lineLimit(1)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .frame(maxWidth: .infinity)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [
                                                Color.accentColor.opacity(colorScheme == .dark ? 0.34 : 0.20),
                                                Color.accentColor.opacity(colorScheme == .dark ? 0.22 : 0.13)
                                            ],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                    .overlay {
                                        Capsule()
                                            .strokeBorder(
                                                Color.accentColor.opacity(colorSchemeContrast == .increased ? 0.9 : 0.45),
                                                lineWidth: colorSchemeContrast == .increased ? 1.25 : 0.75
                                            )
                                            .allowsHitTesting(false)
                                    }
                                    .matchedGeometryEffect(id: "segment-\(feature.name)", in: segmentNamespace)
                            }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .disabled(isDisabled)
                .accessibilityLabel(Text(label))
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(3)
        .background(
            Color.primary.opacity(colorScheme == .dark ? 0.10 : 0.06),
            in: Capsule()
        )
        .overlay {
            Capsule()
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.75)
                .allowsHitTesting(false)
        }
        .opacity(isDisabled ? 0.55 : 1)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("feature-segmented-\(feature.name)")
    }
}

#if DEBUG
#Preview {
    @Previewable @State var value: UInt16 = 1
    let feature = SimulatedValueFactory.makeFeatures()[2]
    ZStack {
        AmbientMeshBackground(category: .gaming)
        SegmentedFeatureControl(
            feature: feature,
            namedValues: feature.namedValues,
            selection: $value,
            isDisabled: false
        )
        .frame(width: 420)
        .padding(24)
    }
    .frame(width: 480, height: 120)
}
#endif
