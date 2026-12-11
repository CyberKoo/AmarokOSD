import SwiftUI

struct FeatureCategoryList: View {
    let categories: [FeatureCategory]
    var counts: [FeatureCategory: Int]?
    let selectedCategory: FeatureCategory?
    let onSelect: (FeatureCategory) -> Void

    @Namespace private var selectionNamespace
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("功能分类")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 10)

            ScrollView {
                VStack(spacing: 2) {
                    ForEach(categories) { category in
                        CategoryRow(
                            category: category,
                            count: counts?[category],
                            isSelected: selectedCategory == category,
                            namespace: selectionNamespace,
                            onSelect: {
                                withAnimation(reduceMotion ? nil : .spring(response: 0.28, dampingFraction: 0.86)) {
                                    onSelect(category)
                                }
                            }
                        )
                    }
                }
                .padding(.vertical, 2)
            }
            .scrollIndicators(.hidden)
            .accessibilityIdentifier("workspace-category-list")
        }
    }
}

private struct CategoryRow: View {
    let category: FeatureCategory
    let count: Int?
    let isSelected: Bool
    let namespace: Namespace.ID
    let onSelect: () -> Void

    @State private var isHovering = false
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 10, style: .continuous)
    }

    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 10) {
                Image(systemName: category.iconName)
                    .font(.system(size: 14, weight: isSelected ? .semibold : .medium))
                    .foregroundStyle(isSelected ? Color.accentColor : Color.secondary)
                    .frame(width: 20)

                Text(category.title)
                    .font(.callout.weight(isSelected ? .semibold : .regular))
                    .foregroundStyle(isSelected || isHovering ? .primary : .secondary)
                    .lineLimit(1)

                Spacer(minLength: 4)

                if let count {
                    Text("\(count)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(count == 0 ? .tertiary : .secondary)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .opacity(count == 0 && !isSelected ? 0.55 : 1)
            .background {
                rowBackground
            }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(category.title)
        .accessibilityValue(count.map { "\($0) 项功能" } ?? "")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("category-\(category.rawValue)")
    }

    @ViewBuilder
    private var rowBackground: some View {
        if isSelected {
            shape
                .fill(Color.primary.opacity(colorScheme == .dark ? 0.13 : 0.08))
                .overlay {
                    if colorSchemeContrast == .increased {
                        shape
                            .strokeBorder(Color.accentColor.opacity(0.8), lineWidth: 1)
                            .allowsHitTesting(false)
                    }
                }
                .matchedGeometryEffect(id: "selected-category", in: namespace)
        } else if isHovering {
            shape
                .fill(Color.primary.opacity(colorScheme == .dark ? 0.045 : 0.03))
        }
    }
}

#Preview {
    ZStack {
        AmbientMeshBackground(category: .picture)
        FeatureCategoryList(
            categories: FeatureCategory.allCases,
            counts: [.picture: 3, .gaming: 3, .color: 2, .inputAndAudio: 2, .lighting: 1, .panelCare: 0],
            selectedCategory: .picture,
            onSelect: { _ in }
        )
        .padding(14)
    }
    .frame(width: 260, height: 500)
}
