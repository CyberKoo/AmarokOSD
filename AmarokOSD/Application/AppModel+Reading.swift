import Foundation

extension AppModel {
    func read(_ feature: AgonFeature) {
        guard let client,
              let displayID = displayStore.selectedID,
              featureStore.writingFeature == nil else { return }
        cancelRead()
        cancelValueSync()
        let previousValue = featureStore.beginRead(for: feature)
        readTask = Task {
            do {
                let value = try await client.read(displayID: displayID, feature: feature.name)
                guard displayStore.selectedID == displayID, !Task.isCancelled else { return }
                featureStore.finishRead(value, for: feature, displayID: displayID)
                persistFeatureValue(value, for: feature)
                draftStore.clearDraft(for: feature.name)
            } catch {
                guard displayStore.selectedID == displayID, !Task.isCancelled else { return }
                featureStore.failRead(
                    for: feature,
                    displayID: displayID,
                    previousValue: previousValue,
                    failure: featureState(for: error)
                )
                if previousValue != nil {
                    show(error)
                }
            }
        }
    }
}
