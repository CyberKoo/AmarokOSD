import SwiftUI

struct DisplaySidebar: View {
    let model: AppModel
    @ObservedObject var displays: DisplayStore
    @ObservedObject var catalog: FeatureCatalogStore
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    init(model: AppModel) {
        self.model = model
        displays = model.displayStore
        catalog = model.catalogStore
    }

    private var categorySelection: Binding<FeatureCategory> {
        Binding(
            get: { catalog.selectedCategory },
            set: { category in
                Task { @MainActor in model.selectCategory(category) }
            }
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            DisplaySelectionControls(
                store: displays,
                onSelect: { id in
                    Task { @MainActor in model.selectDisplay(id) }
                },
                onRefresh: model.refreshDisplays
            )
            .padding(.horizontal, 14)
            .padding(.top, 14)

            FeatureCategoryList(
                categories: catalog.populatedCategories,
                selection: categorySelection
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background {
            Group {
                if reduceTransparency {
                    AppTheme.pageBackground
                } else {
                    SidebarGlassBackground()
                }
            }
            .ignoresSafeArea()
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("workspace-sidebar")
    }
}

#if DEBUG
#Preview {
    DisplaySidebar(model: AppFactory.makeSimulated())
        .frame(width: 260, height: 700)
}
#endif
