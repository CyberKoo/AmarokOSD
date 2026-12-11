import SwiftUI

struct OptionChip: View {
    let title: String
    var subtitle: String?
    var iconName: String?
    var helpText: String?
    var accessibilityValueText: String?
    let isSelected: Bool
    let action: () -> Void
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
    @State private var isHovering = false

    private var increaseContrast: Bool {
        colorSchemeContrast == .increased
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 13, style: .continuous)
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let iconName {
                    Image(systemName: iconName)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(isSelected ? Color.accentColor : Color.secondary)
                        .frame(width: 16)
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.callout.weight(isSelected ? .semibold : .regular))
                        .foregroundStyle(isSelected ? .primary : .secondary)
                        .lineLimit(2)
                    if let subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer(minLength: 4)
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.callout)
                        .foregroundStyle(.tint)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, subtitle == nil ? 9 : 11)
            .frame(maxWidth: .infinity, minHeight: subtitle == nil ? 40 : 48, alignment: .leading)
            .background {
                if isSelected {
                    shape.fill(
                        LinearGradient(
                            colors: [
                                Color.accentColor.opacity(colorScheme == .dark ? 0.24 : 0.16),
                                Color.accentColor.opacity(colorScheme == .dark ? 0.14 : 0.09)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                } else {
                    shape.fill(
                        Color.primary.opacity(
                            isHovering
                                ? (colorScheme == .dark ? 0.10 : 0.07)
                                : (colorScheme == .dark ? 0.05 : 0.035)
                        )
                    )
                }
            }
            .overlay {
                shape
                    .strokeBorder(
                        isSelected
                            ? (increaseContrast ? Color.accentColor : AppTheme.selectedValueBorder)
                            : Color.primary.opacity(increaseContrast ? 0.45 : (colorScheme == .dark ? 0.12 : 0.09)),
                        lineWidth: isSelected ? 1.25 : 0.75
                    )
                    .allowsHitTesting(false)
            }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(title))
        .accessibilityValue(Text(accessibilityValueText ?? subtitle ?? ""))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .help(helpText ?? title)
        .onHover { isHovering = $0 }
    }
}

#Preview {
    ZStack {
        AmbientMeshBackground(category: .gaming)
        HStack(spacing: 10) {
            OptionChip(title: "Gamma 1", isSelected: false, action: {})
            OptionChip(title: "Gamma 2", isSelected: true, action: {})
        }
        .frame(width: 340)
        .padding(24)
    }
}
