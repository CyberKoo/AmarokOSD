import Foundation

extension AppModel {
    func selectFeature(_ name: String?) {
        guard catalogStore.selectedName != name else { return }
        cancelRead()
        catalogStore.selectedName = name
    }

    func selectCategory(_ category: FeatureCategory) {
        cancelRead()
        catalogStore.selectCategory(category, using: featureStore)
    }

    func updateSearchText(_ text: String) {
        let previousName = catalogStore.selectedName
        catalogStore.updateSearchText(text, using: featureStore)
        if catalogStore.selectedName != previousName {
            cancelRead()
        }
    }

    func reconcileFeatureSelection() {
        let previousName = catalogStore.selectedName
        catalogStore.reconcileSelection(using: featureStore)
        if catalogStore.selectedName != previousName {
            cancelRead()
        }
    }

    func presentFeatureSearch() {
        catalogStore.isSearchPresented = true
    }
}
