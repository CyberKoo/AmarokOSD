import Foundation

enum FeatureControlStyle: Equatable {
    case toggle
    case slider(maximum: UInt16)
    case segmented([AgonNamedValue])
    case optionGrid([AgonNamedValue])
    case menu([AgonNamedValue])
    case empty(message: String)
}

extension AgonFeature {
    func controlStyle(for value: AgonValue) -> FeatureControlStyle {
        switch renderStrategy(for: value) {
        case .number(let maximum):
            switch NumericControlKind(maximum: maximum) {
            case .boolean: .toggle
            case .continuous: .slider(maximum: maximum)
            }
        case .capabilityList(let values):
            Self.namedControlStyle(values: values, emptyMessage: "显示器未返回可选值")
        case .maximum(let values):
            Self.namedControlStyle(values: values, emptyMessage: "未找到匹配的预设选项")
        case .staticNamed(let values):
            Self.namedControlStyle(values: values, emptyMessage: "无可用选项")
        }
    }

    private static func namedControlStyle(
        values: [AgonNamedValue],
        emptyMessage: String
    ) -> FeatureControlStyle {
        guard !values.isEmpty else { return .empty(message: emptyMessage) }
        let maxLabelLength = values.map(\.label.count).max() ?? 0
        if values.count <= 4 && maxLabelLength <= 8 {
            return .segmented(values)
        }
        if values.count <= 8 {
            return .optionGrid(values)
        }
        return .menu(values)
    }
}
