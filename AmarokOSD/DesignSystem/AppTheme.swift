import SwiftUI

enum AppTheme {
    static let pagePadding: Double = 28
    static let sectionSpacing: Double = 22
    static let pageBackground = Color(nsColor: .underPageBackgroundColor)
    static let cardBackground = Color(nsColor: .controlBackgroundColor)
    static let detailBackground = Color(nsColor: .textBackgroundColor)
    static let selectedValueBackground = Color.accentColor.opacity(0.08)
    static let selectedValueBorder = Color.accentColor.opacity(0.35)
    static let accentGradient = LinearGradient(
        colors: [Color(red: 0.32, green: 0.86, blue: 0.76), Color(red: 0.25, green: 0.52, blue: 0.94)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
