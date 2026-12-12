import SwiftUI

struct ProbeProgress: View {
    let store: FeatureStateStore
    let total: Int

    var body: some View {
        VStack(spacing: 6) {
            HStack {
                Text("正在检测功能")
                    .font(.caption.weight(.medium))
                Spacer()
                Text("\(store.completedProbes) / \(total)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            ProgressView(value: Double(store.completedProbes), total: Double(max(total, 1)))
                .tint(.accentColor)
        }
        .accessibilityIdentifier("probe-progress")
    }
}

#Preview {
    let store = FeatureStateStore()
    return ProbeProgress(store: store, total: 12)
        .frame(width: 300)
        .padding()
}
