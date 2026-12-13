import SwiftUI

struct DisplaySidebar: View {
    let model: AppModel
    var ambientCategory: FeatureCategory?
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorScheme) private var colorScheme

    private var displays: DisplayStore { model.displayStore }
    private var catalog: FeatureCatalogStore { model.catalogStore }
    private var featureStates: FeatureStateStore { model.featureStore }

    private var activeCategory: FeatureCategory? {
        catalog.hasSearchQuery ? nil : catalog.selectedCategory
    }

    private var categoryCounts: [FeatureCategory: Int]? {
        guard !featureStates.isProbing, !featureStates.states.isEmpty else { return nil }
        return Dictionary(
            uniqueKeysWithValues: catalog.populatedCategories.map { category in
                (
                    category,
                    catalog.visibleItemCount(in: category, using: featureStates, actions: model.actionStore)
                )
            }
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            DisplaySelectionControls(
                store: displays,
                onSelect: { id in
                    Task { @MainActor in model.selectDisplay(id) }
                },
                onRefresh: model.refreshDisplays
            )
            .padding(.horizontal, 14)
            .padding(.top, 12)

            Divider()
                .opacity(0.3)
                .padding(.horizontal, 14)

            FeatureCategoryList(
                categories: catalog.populatedCategories,
                counts: categoryCounts,
                selectedCategory: activeCategory,
                onSelect: { category in
                    Task { @MainActor in model.selectCategory(category) }
                }
            )
            .padding(.horizontal, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background {
            ZStack {
                AmbientMeshBackground(category: ambientCategory)
                if !reduceTransparency {
                    Rectangle()
                        .fill(colorScheme == .dark ? AnyShapeStyle(.ultraThinMaterial) : AnyShapeStyle(.regularMaterial))
                        .ignoresSafeArea()
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("workspace-sidebar")
    }
}

#if DEBUG
#Preview {
    DisplaySidebar(model: AppFactory.makeSimulated(), ambientCategory: .picture)
        .frame(width: 260, height: 700)
}
#endif
