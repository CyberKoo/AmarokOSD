import Foundation

extension AppModel {
    func syncCachedValues(for display: AgonDisplay) {
        guard let client,
              displayStore.selectedID == display.id,
              !featureStore.isProbing,
              featureStore.writingFeature == nil else { return }

        cancelValueSync()
        let featuresToRead = orderedSupportedFeatures(from: featureStore.states)
        guard !featuresToRead.isEmpty else { return }
        let displayID = display.id
        let catalogFeatures = catalogStore.features

        valueSyncTask = Task {
            var didUpdateAny = false
            for feature in featuresToRead {
                guard canContinueValueSync(displayID: displayID) else { return }
                do {
                    let value = try await client.read(displayID: displayID, feature: feature.name)
                    guard canContinueValueSync(displayID: displayID) else { return }
                    featureStore.updateSyncedValue(value, for: feature, displayID: displayID)
                    draftStore.reconcile(with: featureStore)
                    didUpdateAny = true
                } catch {
                    guard canContinueValueSync(displayID: displayID) else { return }
                }
            }
            guard canContinueValueSync(displayID: displayID), didUpdateAny else { return }
            persistCompletedProbe(catalogFeatures: catalogFeatures)
        }
    }

    private func orderedSupportedFeatures(from states: [String: AgonFeatureState]) -> [AgonFeature] {
        let supported = catalogStore.features.filter { feature in
            if case .ready = states[feature.name] { return true }
            return false
        }
        let activeCategory = catalogStore.selectedCategory
        let primary = supported.filter { $0.category == activeCategory }
        let remaining = supported.filter { $0.category != activeCategory }
        return primary + remaining
    }

    private func canContinueValueSync(displayID: String) -> Bool {
        !Task.isCancelled
            && displayStore.selectedID == displayID
            && !featureStore.isProbing
            && featureStore.writingFeature == nil
    }
}
