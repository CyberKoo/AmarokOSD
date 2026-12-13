import Foundation

extension AppModel {
    func invalidateDisplayConnections() {
        client?.invalidateDisplayConnections()
    }

    func refreshDisplays() {
        guard let client, !displayStore.isRefreshing else { return }
        cancelOperations()
        displayStore.isRefreshing = true

        refreshTask = Task {
            do {
                let result = try await client.refresh()
                guard !Task.isCancelled else { return }
                let previousID = displayStore.selectedID
                displayStore.displays = result
                if !result.contains(where: { $0.id == displayStore.selectedID }) {
                    displayStore.selectedID = result.first?.id
                }
                let selectionChanged = displayStore.selectedID != previousID
                var restoreResult: CacheRestoreResult = .miss
                if selectionChanged {
                    draftStore.clearAll()
                    featureStore.reset()
                    actionStore.reset()
                    if let selectedDisplay = displayStore.selectedDisplay {
                        restoreResult = applyCachedFeatures(for: selectedDisplay)
                    }
                } else if featureStore.states.isEmpty, let selectedDisplay = displayStore.selectedDisplay {
                    restoreResult = applyCachedFeatures(for: selectedDisplay)
                }
                displayStore.hasRefreshed = true
                displayStore.isRefreshing = false
                if selectionChanged || featureStore.states.isEmpty || restoreResult == .persistedModel {
                    loadFeaturesAfterCacheCheck(restoreResult)
                }
            } catch {
                guard !Task.isCancelled else { return }
                displayStore.hasRefreshed = true
                displayStore.isRefreshing = false
                show(error)
            }
        }
    }

    func selectDisplay(_ id: String?) {
        guard displayStore.selectedID != id else { return }
        displayStore.selectedID = id
        cancelOperations()
        draftStore.clearAll()
        featureStore.reset()
        actionStore.reset()
        let restoreResult = displayStore.selectedDisplay.map(applyCachedFeatures(for:)) ?? .miss
        loadFeaturesAfterCacheCheck(restoreResult)
    }

    private func loadFeaturesAfterCacheCheck(_ restoreResult: CacheRestoreResult) {
        guard let selectedDisplay = displayStore.selectedDisplay else { return }
        switch restoreResult {
        case .miss:
            probeAllFeatures()
        case .persistedModel:
            syncCachedValues(for: selectedDisplay)
        case .sessionMemory:
            break
        }
    }
}
