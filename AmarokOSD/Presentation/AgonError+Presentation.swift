import Foundation

extension AgonError {
    var title: String {
        switch kind {
        case .invalidArgument: "参数无效"
        case .unsupportedPlatform: "当前系统不支持"
        case .displayNotFound: "未找到显示器"
        case .unsupportedFeature: "不支持此功能"
        case .valueAboveMaximum: "数值超出范围"
        case .transport: "显示器通信失败"
        case .invalidResponse: "显示器响应无效"
        case .writeUncertain: "无法确认设置是否生效"
        case .readbackFailed: "读取设置结果失败"
        case .internal, .unknown: "操作失败"
        }
    }

    var alertMessage: String {
        switch kind {
        case .writeUncertain, .readbackFailed:
            message + "\n\n设置可能已生效，建议先重新读取当前值。"
        default:
            message
        }
    }
}
