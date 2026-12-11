import SwiftUI

struct FloatingGlassBar<Content: View>: View {
    @ViewBuilder let content: Content
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast

    var body: some View {
        let bar = content
            .padding(.horizontal, 16)
            .padding(.vertical, 10)

        if reduceTransparency {
            bar
                .background(AppTheme.cardBackground, in: Capsule())
                .overlay {
                    Capsule()
                        .strokeBorder(
                            AppTheme.cardBorder.opacity(colorSchemeContrast == .increased ? 1 : 0.7),
                            lineWidth: 1
                        )
                        .allowsHitTesting(false)
                }
                .shadow(color: Color.black.opacity(0.18), radius: 14, y: 6)
        } else if #available(macOS 26.0, *) {
            bar
                .glassEffect(.regular.interactive(), in: Capsule())
                .shadow(color: Color.black.opacity(0.12), radius: 12, y: 4)
        } else {
            bar
                .background(.regularMaterial, in: Capsule())
                .overlay {
                    Capsule()
                        .strokeBorder(AppTheme.cardBorder.opacity(0.5), lineWidth: 0.75)
                        .allowsHitTesting(false)
                }
                .shadow(color: Color.black.opacity(0.16), radius: 14, y: 6)
        }
    }
}

#Preview {
    FloatingGlassBar {
        HStack(spacing: 12) {
            Text("已修改 2 项")
                .font(.callout.weight(.medium))
            Button("重置", action: {})
                .liquidGlassButtonStyle()
            Button("应用设置", action: {})
                .liquidGlassButtonStyle(prominent: true)
        }
    }
    .padding(32)
}
