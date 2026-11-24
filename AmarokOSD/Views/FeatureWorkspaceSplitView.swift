import SwiftUI

struct FeatureWorkspaceSplitView: View {
    let model: AppModel
    @ObservedObject var catalog: FeatureCatalogStore
    @ObservedObject var featureStates: FeatureStateStore

    init(model: AppModel) {
        self.model = model
        catalog = model.catalogStore
        featureStates = model.featureStore
    }

    private var selectedFeature: AgonFeature? {
        catalog.visibleFeatures(using: featureStates).first { $0.name == catalog.selectedName }
    }

    private var hasEmptySearchResults: Bool {
        catalog.hasSearchQuery && catalog.visibleFeatures(using: featureStates).isEmpty
    }

    var body: some View {
        HStack(spacing: 0) {
            FeatureWorkspaceView(model: model)
                .frame(minWidth: 240, idealWidth: 280, maxWidth: 320)

            Divider()
                .opacity(0.35)

            detail
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(AppTheme.detailBackground)
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("feature-detail")
        }
        .background(AppTheme.detailBackground)
    }

    @ViewBuilder
    private var detail: some View {
        if hasEmptySearchResults {
            Color.clear
        } else if let selectedFeature {
            FeatureDetailContainer(model: model, feature: selectedFeature)
                .id(selectedFeature.name)
        } else {
            WorkspaceStateContainer {
                ContentUnavailableView(
                    "选择一项功能",
                    systemImage: "slider.horizontal.3",
                    description: Text("从功能列表选择要查看和调整的显示器设置")
                )
            }
        }
    }
}

#if DEBUG
#Preview {
    FeatureWorkspaceSplitView(model: AppFactory.makeSimulated())
        .frame(width: 1_000, height: 700)
}
#endif
