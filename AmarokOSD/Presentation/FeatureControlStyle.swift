import Foundation

enum FeatureControlStyle: Equatable {
    case toggle
    case slider(maximum: UInt16)
    case segmented([AgonNamedValue], sourceNote: String?)
    case optionGrid([AgonNamedValue], sourceNote: String?)
    case menu([AgonNamedValue], sourceNote: String?)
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
            Self.namedControlStyle(values: values, emptyMessage: "设备未报告可选值", sourceNote: nil)
        case .maximum(let values):
            Self.namedControlStyle(values: values, emptyMessage: "设备最大值没有匹配的命名值", sourceNote: nil)
        case .staticNamed(let values):
            Self.namedControlStyle(
                values: values,
                emptyMessage: "没有可用的静态命名值",
                sourceNote: "候选值来自内置名称表，未经设备列表确认。"
            )
        }
    }

    private static func namedControlStyle(
        values: [AgonNamedValue],
        emptyMessage: String,
        sourceNote: String?
    ) -> FeatureControlStyle {
        guard !values.isEmpty else { return .empty(message: emptyMessage) }
        let maxLabelLength = values.map(\.label.count).max() ?? 0
        if values.count <= 4 && maxLabelLength <= 8 {
            return .segmented(values, sourceNote: sourceNote)
        }
        if values.count <= 8 {
            return .optionGrid(values, sourceNote: sourceNote)
        }
        return .menu(values, sourceNote: sourceNote)
    }
}
