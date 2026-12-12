import SwiftUI

struct DisplayControlView: View {
    let model: AppModel
    @State private var columnVisibility: NavigationSplitViewVisibility = .all
    @State private var availableWidth: Double = 0

    private var displays: DisplayStore { model.displayStore }
    private var catalog: FeatureCatalogStore { model.catalogStore }
    private var featureStates: FeatureStateStore { model.featureStore }

    private var searchText: Binding<String> {
        Binding(
            get: { catalog.searchText },
            set: { model.updateSearchText($0) }
        )
    }

    private var ambientCategory: FeatureCategory? {
        catalog.hasSearchQuery ? nil : catalog.selectedCategory
    }

    var body: some View {
        @Bindable var bindableCatalog = catalog
        NavigationSplitView(columnVisibility: $columnVisibility) {
            DisplaySidebar(model: model, ambientCategory: ambientCategory)
                .navigationSplitViewColumnWidth(min: 244, ideal: 260, max: 300)
        } detail: {
            FeatureCategoryStageView(model: model)
                .background {
                    AmbientMeshBackground(category: ambientCategory)
                        .extendedBackgroundIfAvailable()
                }
        }
        .searchable(
            text: searchText,
            isPresented: $bindableCatalog.isSearchPresented,
            placement: .toolbar,
            prompt: "搜索功能或地址"
        )
        .toolbar {
            AppToolbar(model: model)
        }
        .navigationTitle(displays.selectedDisplay?.name ?? "显示器设置")
        .toolbarTitleDisplayMode(.inline)
        .windowToolbarBackground(Color.clear)
        .toolbarSearchMaxWidth(190)
        .background(WidthReader(onChange: updateWidth))
        .onAppear(perform: model.reconcileFeatureSelection)
        .onChange(of: displays.selectedID) { _, _ in
            model.reconcileFeatureSelection()
        }
        .onChange(of: featureStates.isProbing) { _, isProbing in
            if !isProbing {
                model.reconcileFeatureSelection()
            }
        }
    }

    private func updateWidth(_ width: Double) {
        let previousWidth = availableWidth
        availableWidth = width
        if WorkspaceColumnLayout.crossedThreshold(from: previousWidth, to: width) {
            columnVisibility = WorkspaceColumnLayout.visibility(for: width)
        }
    }
}

private extension View {
    @ViewBuilder
    func extendedBackgroundIfAvailable() -> some View {
        if #available(macOS 26.0, *) {
            backgroundExtensionEffect()
        } else {
            self
        }
    }
}

#if DEBUG
#Preview {
    RootView(model: AppFactory.makeSimulated())
        .frame(width: 1280, height: 800)
}
#endif
