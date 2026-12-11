import SwiftUI

struct LiquidGlassModifier<GlassShape: InsettableShape>: ViewModifier {
    let shape: GlassShape
    let isInteractive: Bool
    let tint: Color?
    let fallback: AnyShapeStyle
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast

    func body(content: Content) -> some View {
        if reduceTransparency {
            content
                .background(AppTheme.cardBackground, in: shape)
                .overlay {
                    shape
                        .strokeBorder(
                            AppTheme.cardBorder.opacity(colorSchemeContrast == .increased ? 1 : 0.7),
                            lineWidth: 1
                        )
                        .allowsHitTesting(false)
                }
        } else if #available(macOS 26.0, *) {
            content
                .glassEffect(glass, in: shape)
        } else {
            content
                .background(fallback, in: shape)
                .overlay {
                    shape
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(colorScheme == .dark ? 0.18 : 0.72),
                                    Color.white.opacity(colorScheme == .dark ? 0.04 : 0.18)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: colorSchemeContrast == .increased ? 1 : 0.75
                        )
                        .allowsHitTesting(false)
                }
        }
    }

    @available(macOS 26.0, *)
    private var glass: Glass {
        var result = Glass.regular
        if let tint {
            result = result.tint(tint)
        }
        return result.interactive(isInteractive)
    }
}

extension View {
    func liquidGlass(
        cornerRadius: Double,
        interactive: Bool = false,
        tint: Color? = nil,
        fallback: AnyShapeStyle = AnyShapeStyle(.regularMaterial)
    ) -> some View {
        modifier(
            LiquidGlassModifier(
                shape: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous),
                isInteractive: interactive,
                tint: tint,
                fallback: fallback
            )
        )
    }

    func liquidGlass<GlassShape: InsettableShape>(
        in shape: GlassShape,
        interactive: Bool = false,
        tint: Color? = nil,
        fallback: AnyShapeStyle = AnyShapeStyle(.regularMaterial)
    ) -> some View {
        modifier(
            LiquidGlassModifier(
                shape: shape,
                isInteractive: interactive,
                tint: tint,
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
