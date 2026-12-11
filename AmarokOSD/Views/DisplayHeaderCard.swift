import SwiftUI

struct DisplayHeaderCard: View {
    let display: AgonDisplay
    let supportedFeatureCount: Int?
    var liveBrightness: Double?
    var liveContrast: Double?

    private var metadataLine: String {
        var parts = ["型号 \(display.modelLabel)", "序列号 \(display.serialNumber)"]
        if let supportedFeatureCount {
            parts.append("可用 \(supportedFeatureCount) 项设置")
        }
        return parts.joined(separator: " · ")
    }

    var body: some View {
        SettingsCard {
            HStack(spacing: 16) {
                MonitorPreviewBadge(
                    brightness: liveBrightness ?? 0.55,
                    contrast: liveContrast ?? 0.5
                )

                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 8) {
                        Text(display.name)
                            .font(.title3.weight(.semibold))
                            .lineLimit(1)

                        HStack(spacing: 5) {
                            Circle()
                                .fill(Color.green)
                                .frame(width: 6, height: 6)
                            Text("DDC/CI")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.primary.opacity(0.07), in: Capsule())
                    }

                    Text(metadataLine)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                        .lineLimit(1)
                }

                Spacer(minLength: 8)

                if let liveBrightness {
                    HStack(spacing: 5) {
                        Image(systemName: "sun.max.fill")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text("\(Int((liveBrightness * 100).rounded()))%")
                            .font(.callout.monospacedDigit().weight(.semibold))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .liquidGlass(in: Capsule(), fallback: AnyShapeStyle(.thinMaterial))
                    .accessibilityHidden(true)
                }

                DisplayInfoButton(display: display)
                    .accessibilityIdentifier("stage-display-info")
            }
            .padding(.horizontal, AppTheme.cardPadding)
            .padding(.vertical, 14)
        }
    }
}

private struct MonitorPreviewBadge: View {
    let brightness: Double
    let contrast: Double
    @Environment(\.colorScheme) private var colorScheme

    private var clampedBrightness: Double {
        min(max(brightness, 0.05), 1.0)
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color(red: 0.09, green: 0.10, blue: 0.13))
                    .overlay {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [.white.opacity(0.32), .white.opacity(0.08)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                            .allowsHitTesting(false)
                    }

                RoundedRectangle(cornerRadius: 5.5, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.accentColor.opacity(0.28 + clampedBrightness * 0.58),
                                Color(red: 0.16, green: 0.24, blue: 0.42).opacity(0.4 + clampedBrightness * 0.45),
                                Color(red: 0.08, green: 0.10, blue: 0.16)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay {
                        LinearGradient(
                            colors: [.white.opacity(0.10 + clampedBrightness * 0.22), .clear],
                            startPoint: .topLeading,
                            endPoint: .center
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 5.5, style: .continuous))
                    }
                    .padding(3.5)

                Circle()
                    .fill(Color.accentColor.opacity(0.85))
                    .frame(width: 2.5, height: 2.5)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, 1)
            }
            .frame(width: 68, height: 44)
            .shadow(
                color: Color.accentColor.opacity(colorScheme == .dark ? clampedBrightness * 0.35 : clampedBrightness * 0.18),
                radius: 10,
                y: 2
            )

            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [Color.secondary.opacity(0.45), Color.secondary.opacity(0.25)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 10, height: 6)

            Capsule()
                .fill(Color.secondary.opacity(0.45))
                .frame(width: 28, height: 2.5)
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    ZStack {
        AmbientMeshBackground(category: .picture)
        DisplayHeaderCard(
            display: AgonDisplay(
                id: "1",
                name: "AGON PRO AG276QZD2",
                location: "IOService:/simulation/display-1",
                vendorID: 0x05E3,
                modelID: 0x2762,
                serialNumber: 42
            ),
            supportedFeatureCount: 12,
            liveBrightness: 0.72,
            liveContrast: 0.5
        )
        .frame(width: 620)
        .padding(32)
    }
    .frame(width: 700, height: 220)
}
