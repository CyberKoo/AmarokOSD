import AppKit
import SwiftUI

struct SliderFeatureControl: View {
    let feature: AgonFeature
    let maximum: UInt16
    @Binding var value: UInt16
    let isDisabled: Bool

    @State private var isDragging = false
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var fillColor: Color {
        feature.colorAxisTint ?? Color.accentColor
    }

    private var progress: Double {
        guard maximum > 0 else { return 0 }
        return min(max(Double(value) / Double(maximum), 0), 1)
    }

    private var sliderValue: Binding<Double> {
        Binding(
            get: { Double(value) },
            set: { value = UInt16(max(0, min(Double(maximum), $0.rounded()))) }
        )
    }

    var body: some View {
        HStack(spacing: 10) {
            NumericStepButton(title: "减小\(feature.title)", systemName: "minus", action: decrement)
                .disabled(isDisabled || value == 0)
                .help("减小 1（按住 Option 减小 5）")
                .accessibilityIdentifier("feature-decrement-\(feature.name)")

            glassTrack
                .accessibilityRepresentation {
                    Slider(value: sliderValue, in: 0...Double(max(maximum, 1)))
                        .disabled(maximum == 0 || isDisabled)
                        .accessibilityLabel(Text(feature.title))
                        .accessibilityValue(Text("\(value) / \(maximum)"))
                        .accessibilityIdentifier("feature-value-slider-\(feature.name)")
                }

            NumericStepButton(title: "增大\(feature.title)", systemName: "plus", action: increment)
                .disabled(isDisabled || value >= maximum)
                .help("增大 1（按住 Option 增大 5）")
                .accessibilityIdentifier("feature-increment-\(feature.name)")
        }
    }

    private var glassTrack: some View {
        GeometryReader { proxy in
            let width = max(proxy.size.width, 1)
            let height = proxy.size.height
            let minFillWidth = progress > 0 ? max(height, width * progress) : 0

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.primary.opacity(colorScheme == .dark ? 0.12 : 0.07))
                    .overlay {
                        Capsule()
                            .strokeBorder(
                                Color.primary.opacity(colorSchemeContrast == .increased ? 0.45 : 0.12),
                                lineWidth: 0.75
                            )
                            .allowsHitTesting(false)
                    }

                if minFillWidth > 0 {
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [
                                    fillColor.opacity(colorScheme == .dark ? 0.78 : 0.85),
                                    fillColor.opacity(colorScheme == .dark ? 0.96 : 1.0)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .overlay(alignment: .top) {
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [.white.opacity(0.32), .clear],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(height: height * 0.45)
                                .padding(.horizontal, 2)
                                .padding(.top, 1)
                                .allowsHitTesting(false)
                        }
                        .frame(width: min(width, minFillWidth))
                        .shadow(
                            color: fillColor.opacity(isDragging ? 0.45 : 0.20),
                            radius: isDragging ? 10 : 5,
                            y: 1
                        )
                }

                HStack {
                    Image(systemName: feature.iconName)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(minFillWidth >= 34 ? Color.white.opacity(0.95) : Color.secondary)
                        .scaleEffect(isDragging ? 1.08 : 1.0)
                        .padding(.leading, 11)
                    Spacer()
                }
                .allowsHitTesting(false)
            }
            .contentShape(Capsule())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        guard !isDisabled, maximum > 0 else { return }
                        isDragging = true
                        let fraction = min(max(gesture.location.x / width, 0), 1)
                        let updated = UInt16((fraction * Double(maximum)).rounded())
                        if updated != value {
                            value = updated
                        }
                    }
                    .onEnded { _ in
                        isDragging = false
                    }
            )
            .animation(reduceMotion ? nil : .spring(response: 0.22, dampingFraction: 0.86), value: isDragging)
        }
        .frame(height: 34)
        .opacity(isDisabled ? 0.55 : 1)
    }

    private var stepSize: Int {
        NSEvent.modifierFlags.contains(.option) ? 5 : 1
    }

    private func decrement() {
        value = UInt16(max(0, Int(value) - stepSize))
    }

    private func increment() {
        value = UInt16(min(Int(maximum), Int(value) + stepSize))
    }
}

#if DEBUG
#Preview {
    @Previewable @State var value: UInt16 = 62
    ZStack {
        AmbientMeshBackground(category: .picture)
        SliderFeatureControl(
            feature: SimulatedValueFactory.makeFeatures()[0],
            maximum: 100,
            value: $value,
            isDisabled: false
        )
        .frame(width: 500)
        .padding(24)
    }
    .frame(width: 560, height: 140)
}
#endif
