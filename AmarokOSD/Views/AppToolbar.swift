import SwiftUI

struct AppToolbar: ToolbarContent {
    let model: AppModel

    private var displays: DisplayStore { model.displayStore }
    private var featureStates: FeatureStateStore { model.featureStore }

    var body: some ToolbarContent {
        ToolbarItemGroup(placement: .primaryAction) {
            if featureStates.isProbing {
                Button("停止检测", systemImage: "stop.circle", action: model.cancelProbe)
                    .labelStyle(.titleAndIcon)
                    .help("停止当前功能检测")
                    .accessibilityIdentifier("probe-cancel")
            } else {
                Button("重新检测", systemImage: "dot.radiowaves.left.and.right", action: model.probeAllFeatures)
                    .labelStyle(.titleAndIcon)
                    .disabled(
                        displays.selectedDisplay == nil
                            || displays.isRefreshing
                            || featureStates.writingFeature != nil
                    )
                    .help("重新检测当前显示器支持的功能")
                    .accessibilityIdentifier("probe-all")
            }
        }
    }
}
