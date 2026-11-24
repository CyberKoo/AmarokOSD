import SwiftUI

struct DisplayControlView: View {
    let model: AppModel
    @ObservedObject var displays: DisplayStore
    @ObservedObject var catalog: FeatureCatalogStore
    @ObservedObject var featureStates: FeatureStateStore
    @State private var columnVisibility: NavigationSplitViewVisibility = .all
    @State private var availableWidth: Double = 0

    init(model: AppModel) {
        self.model = model
        displays = model.displayStore
        catalog = model.catalogStore
        featureStates = model.featureStore
    }

    private var searchText: Binding<String> {
        Binding(
            get: { catalog.searchText },
            set: { model.updateSearchText($0) }
        )
    }

    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            DisplaySidebar(model: model)
                .navigationSplitViewColumnWidth(min: 210, ideal: 230, max: 280)
        } detail: {
            FeatureWorkspaceSplitView(model: model)
        }
        .navigationSplitViewStyle(.balanced)
        .searchable(
            text: searchText,
            isPresented: $catalog.isSearchPresented,
            placement: .toolbar,
            prompt: "搜索功能或地址"
        )
        .toolbar {
            AppToolbar(model: model)
        }
        .navigationTitle(displays.selectedDisplay?.name ?? "显示器设置")
        .toolbarTitleDisplayMode(.inline)
        .windowToolbarBackground(AppTheme.pageBackground)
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

#if DEBUG
#Preview {
    RootView(model: AppFactory.makeSimulated())
        .frame(width: 1280, height: 800)
}
#endif
