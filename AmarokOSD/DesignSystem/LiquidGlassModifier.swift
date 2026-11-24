import SwiftUI

struct LiquidGlassModifier: ViewModifier {
    let cornerRadius: Double
    let isInteractive: Bool
    let fallback: AnyShapeStyle
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    func body(content: Content) -> some View {
        if reduceTransparency {
            content
                .background(AppTheme.cardBackground, in: shape)
        } else if #available(macOS 26.0, *) {
            content
                .glassEffect(glass, in: shape)
        } else {
            content
                .background(fallback, in: shape)
        }
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: cornerRadius)
    }

    @available(macOS 26.0, *)
    private var glass: Glass {
        Glass.regular.interactive(isInteractive)
    }
}

extension View {
    func liquidGlass(
        cornerRadius: Double,
        interactive: Bool = false,
        fallback: AnyShapeStyle = AnyShapeStyle(.regularMaterial)
    ) -> some View {
        modifier(
            LiquidGlassModifier(
                cornerRadius: cornerRadius,
                isInteractive: interactive,
                fallback: fallback
            )
        )
    }

    @ViewBuilder
    func liquidGlassButtonStyle(prominent: Bool = false) -> some View {
        if #available(macOS 26.0, *) {
            if prominent {
                buttonStyle(.glassProminent)
            } else {
                buttonStyle(.glass)
            }
        } else {
            if prominent {
                buttonStyle(.borderedProminent)
            } else {
                buttonStyle(.bordered)
            }
        }
    }
}
