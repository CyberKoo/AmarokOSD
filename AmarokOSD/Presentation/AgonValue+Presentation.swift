import Foundation

extension AgonValue {
    func displayText(for feature: AgonFeature) -> String {
        let metadataNamedValues = namedValues.isEmpty ? feature.namedValues : namedValues
        if feature.valueDomain == .named,
           let named = metadataNamedValues.first(where: { $0.value == current }) {
            return named.label
        }
        if feature.valueDomain == .number && maximum == 1 {
            switch current {
            case 0: return "关闭"
            case 1: return "开启"
            default: break
            }
        }
        return "\(current)"
    }

    func unmatchedValueMessage(
        for feature: AgonFeature,
        availableValues: [AgonNamedValue]
    ) -> String? {
        guard !availableValues.isEmpty,
              !availableValues.contains(where: { $0.value == current }) else {
            return nil
        }
        let metadataNamedValues = namedValues.isEmpty ? feature.namedValues : namedValues
        if let named = metadataNamedValues.first(where: { $0.value == current }) {
            return "当前值：\(named.label)（\(current)），未在显示器上报的可选列表中。"
        }
        return "当前值（\(current)）未在显示器上报的可选列表中。"
    }
}
