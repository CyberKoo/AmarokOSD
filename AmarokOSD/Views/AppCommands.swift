import SwiftUI

struct AppCommands: Commands {
    let model: AppModel
    let onAbout: () -> Void

    private var displays: DisplayStore { model.displayStore }
    private var featureStates: FeatureStateStore { model.featureStore }

    var body: some Commands {
        CommandGroup(replacing: .appInfo) {
            Button("关于 AmarokOSD", action: onAbout)
        }
        CommandGroup(after: .sidebar) {
            Button("刷新显示器", action: model.refreshDisplays)
                .keyboardShortcut("r", modifiers: .command)
                .disabled(displays.isRefreshing)

            if featureStates.isProbing {
                Button("停止检测", action: model.cancelProbe)
            } else {
                Button("重新检测", action: model.probeAllFeatures)
                    .disabled(
                        displays.selectedDisplay == nil
                            || displays.isRefreshing
                            || featureStates.writingFeature != nil
                    )
            }
        }
        CommandGroup(after: .textEditing) {
            Button("搜索功能", action: model.presentFeatureSearch)
                .keyboardShortcut("f", modifiers: .command)
                .disabled(displays.selectedDisplay == nil)
        }
    }
}
