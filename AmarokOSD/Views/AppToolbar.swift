import SwiftUI

struct AppToolbar: ToolbarContent {
    let model: AppModel

    private var displays: DisplayStore { model.displayStore }
    private var featureStates: FeatureStateStore { model.featureStore }

    var body: some ToolbarContent {
        ToolbarItemGroup(placement: .primaryAction) {
            if featureStates.isProbing {
                Button("取消探测", systemImage: "stop", action: model.cancelProbe)
                    .accessibilityIdentifier("probe-cancel")
            } else {
                Button("探测全部", systemImage: "wand.and.rays", action: model.probeAllFeatures)
                    .disabled(
                        displays.selectedDisplay == nil
                            || displays.isRefreshing
                            || featureStates.writingFeature != nil
                    )
                    .accessibilityIdentifier("probe-all")
            }
        }
    }
}
