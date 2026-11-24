import SwiftUI

struct FeatureHeader: View {
    let feature: AgonFeature
    let state: AgonFeatureState
    let isWriting: Bool
    let isReading: Bool
    let onRead: () -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 16) {
                title(singleLine: true)
                Spacer(minLength: 12)
                readButton
            }
            VStack(alignment: .leading, spacing: 16) {
                title(singleLine: false)
                readButton
            }
        }
    }

    private func title(singleLine: Bool) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Label(feature.title, systemImage: feature.iconName)
                .font(.title.bold())
                .lineLimit(singleLine ? 1 : 2)
            Text("\(feature.name) · DDC \(feature.address)")
                .font(.callout)
                .foregroundStyle(.secondary)
                .textSelection(.enabled)
                .lineLimit(singleLine ? 1 : 2)
                .accessibilityIdentifier("feature-metadata")
        }
        .fixedSize(horizontal: singleLine, vertical: true)
        .layoutPriority(1)
    }

    private var readButton: some View {
        Button(action: onRead) {
            if isReading {
                ProgressView()
                    .controlSize(.small)
                    .frame(minWidth: 72)
            } else {
                Label("重新读取", systemImage: "arrow.clockwise")
            }
        }
        .liquidGlassButtonStyle()
        .controlSize(.large)
        .disabled(state == .loading || isWriting || isReading)
        .fixedSize()
        .accessibilityIdentifier("feature-read")
    }
}

#if DEBUG
#Preview {
    FeatureHeader(
        feature: SimulatedValueFactory.makeFeatures()[0],
        state: .ready(AgonValue(current: 25, maximum: 100, namedValues: [], capabilities: [])),
        isWriting: false,
        isReading: false,
        onRead: {}
    )
    .padding()
}
#endif
