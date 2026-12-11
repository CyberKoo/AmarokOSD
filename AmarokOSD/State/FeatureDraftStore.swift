import Observation

struct PendingFeatureChange: Equatable, Sendable {
    let feature: AgonFeature
    let value: UInt16
}

@MainActor
@Observable
final class FeatureDraftStore {
    private(set) var drafts: [String: UInt16] = [:]

    func value(for feature: AgonFeature, current: AgonValue) -> UInt16 {
        drafts[feature.name] ?? current.current
    }

    func setDraft(_ value: UInt16, for feature: AgonFeature, current: AgonValue) {
        if value == current.current {
            drafts.removeValue(forKey: feature.name)
        } else {
            drafts[feature.name] = value
        }
    }

    func isDirty(_ feature: AgonFeature, current: AgonValue) -> Bool {
        guard let draft = drafts[feature.name] else { return false }
        return draft != current.current
    }

    func pendingChanges(
        in features: [AgonFeature],
        featureStates: FeatureStateStore
    ) -> [PendingFeatureChange] {
        features.compactMap { feature in
            guard let draft = drafts[feature.name],
                  case .ready(let current) = featureStates.state(for: feature),
                  draft != current.current,
                  feature.canWrite(draft, for: current) else {
                return nil
            }
            return PendingFeatureChange(feature: feature, value: draft)
        }
    }

    func clearDraft(for featureName: String) {
        drafts.removeValue(forKey: featureName)
    }

    func clearAll() {
        drafts.removeAll()
    }

    func reconcile(with featureStates: FeatureStateStore) {
        for (name, draft) in drafts {
            guard case .ready(let current)? = featureStates.states[name],
                  draft != current.current else {
                drafts.removeValue(forKey: name)
                continue
            }
        }
    }
}
