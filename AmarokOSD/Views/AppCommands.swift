import SwiftUI

struct AppCommands: Commands {
    let model: AppModel
    let onAbout: () -> Void
    @ObservedObject var displays: DisplayStore
    @ObservedObject var featureStates: FeatureStateStore

    init(model: AppModel, onAbout: @escaping () -> Void) {
        self.model = model
        self.onAbout = onAbout
        displays = model.displayStore
        featureStates = model.featureStore
    }

    var body: some Commands {
        CommandGroup(replacing: .appInfo) {
            Button("关于 AmarokOSD", action: onAbout)
        }
        CommandGroup(after: .sidebar) {
            Button("刷新显示器", action: model.refreshDisplays)
                .keyboardShortcut("r", modifiers: .command)
                .disabled(displays.isRefreshing)

            if featureStates.isProbing {
                Button("取消探测", action: model.cancelProbe)
            } else {
                Button("探测全部", action: model.probeAllFeatures)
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
