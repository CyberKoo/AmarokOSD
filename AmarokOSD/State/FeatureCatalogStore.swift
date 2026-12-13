import Foundation
import Observation

@MainActor
@Observable
final class FeatureCatalogStore {
    let features: [AgonFeature]
    let actions: [AgonAction]
    var selectedName: String?
    var selectedCategory = FeatureCategory.picture
    var searchText = ""
    var isSearchPresented = false

    init(features: [AgonFeature], actions: [AgonAction] = []) {
        self.features = features
        self.actions = actions
        selectedName = features.first?.name
    }

    var selectedFeature: AgonFeature? {
        features.first { $0.name == selectedName }
    }

    var hasSearchQuery: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var filteredFeatures: [AgonFeature] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return features }
        return features.filter {
            $0.title.localizedStandardContains(query)
                || $0.name.localizedStandardContains(query)
                || $0.address.localizedStandardContains(query)
        }
    }

    var filteredActions: [AgonAction] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return actions }
        return actions.filter {
            $0.title.localizedStandardContains(query)
                || $0.name.localizedStandardContains(query)
                || $0.address.localizedStandardContains(query)
        }
    }

    var populatedCategories: [FeatureCategory] {
        FeatureCategory.allCases.filter { category in
            features.contains { $0.category == category }
                || actions.contains { $0.category == category }
        }
    }

    func visibleFeatures(using featureStates: FeatureStateStore) -> [AgonFeature] {
        let candidates = hasSearchQuery ? filteredFeatures : filteredFeatures(in: selectedCategory)
        return featureStates.visibleFeatures(from: candidates)
    }

    func visibleActions(using actionStates: ActionStateStore) -> [AgonAction] {
        let candidates = hasSearchQuery ? filteredActions : filteredActions(in: selectedCategory)
        return actionStates.visibleActions(from: candidates)
    }

    func visibleFeatureCount(in category: FeatureCategory, using featureStates: FeatureStateStore) -> Int {
        let categoryFeatures = features.filter { $0.category == category }
        return featureStates.visibleFeatures(from: categoryFeatures).count
    }

    func visibleItemCount(
        in category: FeatureCategory,
        using featureStates: FeatureStateStore,
        actions actionStates: ActionStateStore
    ) -> Int {
        let categoryActions = actions.filter { $0.category == category }
        return visibleFeatureCount(in: category, using: featureStates)
            + actionStates.visibleActions(from: categoryActions).count
    }

    func filteredFeatures(in category: FeatureCategory) -> [AgonFeature] {
        filteredFeatures.filter { $0.category == category }
    }

    func filteredActions(in category: FeatureCategory) -> [AgonAction] {
        filteredActions.filter { $0.category == category }
    }

    func selectCategory(_ category: FeatureCategory, using featureStates: FeatureStateStore) {
        selectedCategory = category
        searchText = ""
        isSearchPresented = false

        let visibleFeatures = visibleFeatures(using: featureStates)
        if let first = visibleFeatures.first {
            selectedName = first.name
        } else if featureStates.isProbing || featureStates.states.isEmpty {
            selectedName = features.first { $0.category == category }?.name
        } else {
            selectedName = nil
        }
    }

    func updateSearchText(_ text: String, using featureStates: FeatureStateStore) {
        searchText = text
        guard hasSearchQuery else {
            if let selectedFeature {
                selectedCategory = selectedFeature.category
            }
            reconcileSelection(using: featureStates)
            return
        }

        let results = visibleFeatures(using: featureStates)
        guard !results.isEmpty else { return }
        if !results.contains(where: { $0.name == selectedName }) {
            selectedName = results.first?.name
        }
    }

    func reconcileSelection(using featureStates: FeatureStateStore) {
        let visibleFeatures = visibleFeatures(using: featureStates)
        guard !visibleFeatures.isEmpty else { return }
        if !visibleFeatures.contains(where: { $0.name == selectedName }) {
            selectedName = visibleFeatures.first?.name
        }
    }
}
