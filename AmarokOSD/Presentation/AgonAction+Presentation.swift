import Foundation

extension AgonAction {
    var title: String {
        switch name {
        case "pixel-refresh": "像素刷新"
        default: name.replacingOccurrences(of: "-", with: " ").capitalized
        }
    }

    var subtitle: String {
        switch name {
        case "pixel-refresh": "手动执行一次 OLED 像素清理，期间屏幕会黑屏数分钟"
        default: "向显示器发送一次性操作指令"
        }
    }

    var buttonTitle: String {
        switch name {
        case "pixel-refresh": "立即刷新"
        default: "执行"
        }
    }

    var iconName: String {
        switch name {
        case "pixel-refresh": "sparkles.rectangle.stack"
        default: "bolt.circle"
        }
    }

    var category: FeatureCategory {
        switch name {
        case "pixel-refresh": .panelCare
        default: .other
        }
    }

    var requiresConfirmation: Bool {
        switch name {
        case "pixel-refresh": true
        default: false
        }
    }

    var confirmationTitle: String {
        switch name {
        case "pixel-refresh": "确认启动像素刷新？"
        default: "确认执行\(title)？"
        }
    }

    var confirmationMessage: String {
        switch name {
        case "pixel-refresh": "显示器将立即进入 OLED 像素清理流程，期间屏幕会黑屏数分钟，请勿切断电源。"
        default: "执行此操作可能中断当前画面显示。"
        }
    }

    var confirmButtonTitle: String {
        switch name {
        case "pixel-refresh": "开始刷新"
        default: "执行"
        }
    }

    var completedTitle: String {
        switch name {
        case "pixel-refresh": "已启动像素刷新"
        default: "已执行\(title)"
        }
    }

    var completedMessage: String {
        switch name {
        case "pixel-refresh": "已向显示器发送像素刷新指令。屏幕可能会黑屏数分钟以完成面板清理。"
        default: "已向显示器发送操作指令。"
        }
    }
}
