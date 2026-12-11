import SwiftUI

struct SettingsCard<Content: View>: View {
    var title: String?
    var subtitle: String?
    @ViewBuilder let content: Content
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                    if let subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
                .padding(.horizontal, 6)
            }

            VStack(alignment: .leading, spacing: 0) {
                content
            }
            .background {
                if reduceTransparency {
                    shape.fill(AppTheme.cardBackground)
                } else {
                    shape.fill(colorScheme == .dark ? AnyShapeStyle(.ultraThinMaterial) : AnyShapeStyle(.regularMaterial))
                }
            }
            .clipShape(shape)
            .overlay {
                shape
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(topRimOpacity),
                                Color.white.opacity(bottomRimOpacity)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: colorSchemeContrast == .increased ? 1 : 0.75
                    )
                    .allowsHitTesting(false)
            }
            .shadow(
                color: Color.black.opacity(colorScheme == .dark ? 0.22 : 0.06),
                radius: colorScheme == .dark ? 16 : 10,
                y: colorScheme == .dark ? 6 : 3
            )
        }
    }

    private var topRimOpacity: Double {
        if colorSchemeContrast == .increased { return colorScheme == .dark ? 0.45 : 0.6 }
        return colorScheme == .dark ? 0.18 : 0.85
    }

    private var bottomRimOpacity: Double {
        if colorSchemeContrast == .increased { return colorScheme == .dark ? 0.25 : 0.4 }
        return colorScheme == .dark ? 0.04 : 0.22
    }
}

#Preview {
    ZStack {
        AmbientMeshBackground(category: .gaming)
        SettingsCard(title: "画面", subtitle: "3 项") {
            Text("亮度")
                .padding(AppTheme.cardPadding)
            Divider()
                .opacity(0.35)
            Text("对比度")
                .padding(AppTheme.cardPadding)
        }
        .frame(width: 480)
        .padding(32)
    }
    .frame(width: 600, height: 320)
}
