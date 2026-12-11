import SwiftUI

struct AmbientMeshBackground: View {
    var category: FeatureCategory?
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if reduceTransparency {
                AppTheme.pageBackground
            } else if #available(macOS 15.0, *) {
                MeshGradient(
                    width: 3,
                    height: 3,
                    points: [
                        [0.0, 0.0], [0.5, 0.0], [1.0, 0.0],
                        [0.0, 0.5], [0.55, 0.45], [1.0, 0.5],
                        [0.0, 1.0], [0.5, 1.0], [1.0, 1.0]
                    ],
                    colors: meshColors
                )
            } else {
                fallbackGradients
            }
        }
        .ignoresSafeArea()
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.55), value: category)
    }

    private var palette: (primary: Color, secondary: Color, accent: Color) {
        switch category {
        case .picture:
            return (
                Color(red: 0.96, green: 0.62, blue: 0.24),
                Color(red: 0.24, green: 0.52, blue: 0.94),
                Color(red: 0.95, green: 0.42, blue: 0.22)
            )
        case .gaming:
            return (
                Color(red: 0.54, green: 0.30, blue: 0.96),
                Color(red: 0.95, green: 0.32, blue: 0.24),
                Color(red: 0.25, green: 0.44, blue: 0.98)
            )
        case .color:
            return (
                Color(red: 0.92, green: 0.34, blue: 0.62),
                Color(red: 0.22, green: 0.72, blue: 0.94),
                Color(red: 0.62, green: 0.36, blue: 0.96)
            )
        case .inputAndAudio:
            return (
                Color(red: 0.22, green: 0.60, blue: 0.96),
                Color(red: 0.36, green: 0.44, blue: 0.88),
                Color(red: 0.18, green: 0.78, blue: 0.84)
            )
        case .lighting:
            return (
                Color(red: 0.72, green: 0.32, blue: 0.98),
                Color(red: 0.16, green: 0.82, blue: 0.88),
                Color(red: 0.96, green: 0.48, blue: 0.28)
            )
        case .panelCare:
            return (
                Color(red: 0.18, green: 0.78, blue: 0.64),
                Color(red: 0.22, green: 0.56, blue: 0.88),
                Color(red: 0.30, green: 0.84, blue: 0.56)
            )
        case .other, nil:
            return (
                Color(red: 0.36, green: 0.50, blue: 0.86),
                Color(red: 0.88, green: 0.36, blue: 0.24),
                Color(red: 0.30, green: 0.38, blue: 0.58)
            )
        }
    }

    @available(macOS 15.0, *)
    private var meshColors: [Color] {
        let p = palette
        if colorScheme == .dark {
            let base = Color(red: 0.06, green: 0.07, blue: 0.10)
            let mid = Color(red: 0.09, green: 0.10, blue: 0.14)
            return [
                base.mix(with: p.primary, by: 0.24), mid, base.mix(with: p.secondary, by: 0.22),
                mid.mix(with: p.primary, by: 0.10), base, mid.mix(with: p.accent, by: 0.16),
                base, mid.mix(with: p.secondary, by: 0.12), base.mix(with: p.primary, by: 0.18)
            ]
        } else {
            let base = Color(red: 0.95, green: 0.96, blue: 0.98)
            let mid = Color(red: 0.92, green: 0.94, blue: 0.97)
            return [
                base.mix(with: p.primary, by: 0.14), base, base.mix(with: p.secondary, by: 0.13),
                mid.mix(with: p.primary, by: 0.06), base, mid.mix(with: p.accent, by: 0.09),
                base, mid.mix(with: p.secondary, by: 0.08), base.mix(with: p.primary, by: 0.11)
            ]
        }
    }

    private var fallbackGradients: some View {
        let p = palette
        let opacity = colorScheme == .dark ? 0.18 : 0.12
        return ZStack {
            AppTheme.pageBackground
            RadialGradient(
                colors: [p.primary.opacity(opacity), .clear],
                center: .topLeading,
                startRadius: 20,
                endRadius: 520
            )
            RadialGradient(
                colors: [p.secondary.opacity(opacity), .clear],
                center: .bottomTrailing,
                startRadius: 20,
                endRadius: 560
            )
        }
    }
}

#Preview("深色 · 游戏") {
    AmbientMeshBackground(category: .gaming)
        .frame(width: 900, height: 600)
        .preferredColorScheme(.dark)
}

#Preview("浅色 · 画面") {
    AmbientMeshBackground(category: .picture)
        .frame(width: 900, height: 600)
        .preferredColorScheme(.light)
}
