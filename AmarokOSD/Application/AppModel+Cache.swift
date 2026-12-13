import Foundation

extension AppModel {
    enum CacheRestoreResult {
        case miss
        case sessionMemory
        case persistedModel
    }

    func restoreCachedFeatures(for display: AgonDisplay) -> CacheRestoreResult {
        if featureStore.restoreCachedProbe(for: display.id) {
            _ = actionStore.restoreCachedProbe(for: display.id)
            return .sessionMemory
        }
        guard let persisted = probeCache?.load(
            for: display,
            catalogFeatures: catalogStore.features,
            catalogActions: catalogStore.actions
        ) else {
            return .miss
        }
        featureStore.restoreProbeStates(persisted.features, for: display.id)
        actionStore.restoreProbeStates(persisted.actions, for: display.id)
        return .persistedModel
    }

    func applyCachedFeatures(for display: AgonDisplay) -> CacheRestoreResult {
        let result = restoreCachedFeatures(for: display)
        if result != .miss {
            reconcileFeatureSelection()
        }
        return result
    }

    func persistCompletedProbe(catalogFeatures: [AgonFeature]) {
        guard let display = displayStore.selectedDisplay else { return }
        probeCache?.save(
            states: featureStore.states,
            actionStates: actionStore.states,
            for: display,
            catalogFeatures: catalogFeatures,
            catalogActions: catalogStore.actions
        )
    }

    func persistFeatureValue(_ value: AgonValue, for feature: AgonFeature) {
        guard let display = displayStore.selectedDisplay else { return }
        probeCache?.updateFeature(feature.name, value: value, for: display)
    }
}
