import SwiftUI

struct FeatureListRow: View {
    let feature: AgonFeature
    @ObservedObject var store: FeatureStateStore

    private var stateDescription: String {
        switch store.state(for: feature) {
        case .idle: "未读取"
        case .loading: "正在读取"
        case .unsupported: "不支持"
        case .ready(let value): "当前值 \(value.displayText(for: feature))"
        case .failed: "读取失败"
        }
    }

    var body: some View {
        HStack(spacing: 11) {
            Image(systemName: feature.iconName)
                .font(.system(size: 15, weight: .medium))
                .frame(width: 22)

            Text(feature.title)
                .font(.body)
                .lineLimit(2)

            Spacer(minLength: 6)

            FeatureListValue(feature: feature, state: store.state(for: feature))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
        .contentShape(Rectangle())
        .foregroundStyle(.primary)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text(feature.title))
        .accessibilityValue(Text(stateDescription))
        .accessibilityHint(Text("在右侧调整设置"))
        .help("\(feature.title)：\(stateDescription)")
        .accessibilityIdentifier("feature-row-\(feature.name)")
    }
}

private struct FeatureListValue: View {
    let feature: AgonFeature
    let state: AgonFeatureState

    var body: some View {
        Group {
            switch state {
            case .idle:
                Text("—")
                    .foregroundStyle(.tertiary)
            case .loading:
                ProgressView()
                    .controlSize(.small)
            case .unsupported:
                Text("不支持")
                    .foregroundStyle(.tertiary)
            case .ready(let value):
                Text(value.displayText(for: feature))
                    .monospacedDigit()
                    .lineLimit(2)
            case .failed:
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                    .help("读取失败")
            }
        }
        .font(.callout)
        .foregroundStyle(.secondary)
        .frame(maxWidth: 104, alignment: .trailing)
    }
}

#if DEBUG
#Preview {
    FeatureListRow(
        feature: SimulatedValueFactory.makeFeatures()[0],
        store: FeatureStateStore()
    )
    .frame(width: 280)
}
#endif
