import SwiftUI

enum AppTheme {
    static let pagePadding: Double = 24
    static let sectionSpacing: Double = 18
    static let cardCornerRadius: Double = 18
    static let cardPadding: Double = 16
    static let contentMaxWidth: Double = 700

    static let pageBackground = Color(nsColor: .windowBackgroundColor)
    static let cardBackground = Color(nsColor: .controlBackgroundColor)
    static let cardBorder = Color(nsColor: .separatorColor)
    static let selectedValueBackground = Color.accentColor.opacity(0.14)
    static let selectedValueBorder = Color.accentColor.opacity(0.55)
}
