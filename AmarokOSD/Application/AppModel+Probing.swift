import Foundation

extension AppModel {
    func probeAllFeatures() {
        guard let client,
              let displayID = displayStore.selectedID,
              !featureStore.isProbing,
              !isMutationInFlight else { return }
        cancelRead()
        cancelValueSync()
        probeTask?.cancel()
        probeTask = nil
        let features = catalogStore.features
        let actions = catalogStore.actions
        featureStore.beginProbe(features: features)

        probeTask = Task {
            for (index, feature) in features.enumerated() {
                guard canContinueProbe(displayID: displayID) else { return }
                do {
                    let result = try await client.probe(displayID: displayID, feature: feature.name)
                    guard canContinueProbe(displayID: displayID) else { return }
                    let state: AgonFeatureState = if result.isSupported, let value = result.value {
                        .ready(value)
                    } else {
                        .unsupported
                    }
                    featureStore.recordProbe(state, for: feature, completed: index + 1)
                } catch {
                    guard canContinueProbe(displayID: displayID) else { return }
                    featureStore.recordProbe(featureState(for: error), for: feature, completed: index + 1)
                }
            }
            for action in actions {
                guard canContinueProbe(displayID: displayID) else { return }
                let supported = (try? await client.isActionSupported(displayID: displayID, action: action.name)) ?? false
                guard canContinueProbe(displayID: displayID) else { return }
                actionStore.recordSupport(supported, for: action)
            }
            guard canContinueProbe(displayID: displayID) else { return }
            featureStore.finishProbe(for: displayID)
            actionStore.finishProbe(for: displayID)
            persistCompletedProbe(catalogFeatures: features)
            draftStore.reconcile(with: featureStore)
        }
    }

    func cancelProbe() {
        probeTask?.cancel()
        probeTask = nil
        featureStore.cancelProbe()
    }

    private func canContinueProbe(displayID: String) -> Bool {
        !Task.isCancelled && displayStore.selectedID == displayID
    }
}
