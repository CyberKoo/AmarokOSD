import SwiftUI

struct OptionChip: View {
    let title: String
    var subtitle: String?
    let isSelected: Bool
    let action: () -> Void
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
    @State private var isHovering = false

    private var increaseContrast: Bool {
        colorSchemeContrast == .increased
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 12)
    }

    private var background: Color {
        if isSelected {
            return AppTheme.selectedValueBackground
        }
        return isHovering ? Color.primary.opacity(0.04) : AppTheme.cardBackground
    }

    private var border: Color {
        if isSelected {
            return increaseContrast ? Color.accentColor : AppTheme.selectedValueBorder
        }
        return Color(nsColor: .separatorColor).opacity(increaseContrast ? 1 : 0.5)
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.callout)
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
                        .foregroundStyle(.tint)
                }
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 11)
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            .background(background, in: shape)
            .overlay {
                shape.strokeBorder(border, lineWidth: 1)
            }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(title))
        .accessibilityValue(Text(subtitle ?? ""))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .help(title)
        .onHover { isHovering = $0 }
    }
}
