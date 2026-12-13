import Testing
@testable import AmarokOSD

@MainActor
struct FeatureCatalogStoreTests {
    private var brightness: AgonFeature {
        TestFixtures.feature()
    }

    private var gamma: AgonFeature {
        TestFixtures.feature(name: "gamma", address: "0x32")
    }

    private var inputSource: AgonFeature {
        TestFixtures.feature(name: "input-source", address: "0x40")
    }

    private var pixelOrbiting: AgonFeature {
        TestFixtures.feature(name: "pixel-orbiting", address: "0x60")
    }

    @Test
    func initialSelectionAndBlankSearch() {
        let states = readyStates(for: [brightness, gamma])
        let store = FeatureCatalogStore(features: [brightness, gamma])

        #expect(store.selectedName == "brightness")
        #expect(store.selectedFeature == brightness)
        #expect(!store.hasSearchQuery)

        store.updateSearchText("  \n", using: states)

        #expect(!store.hasSearchQuery)
        #expect(store.filteredFeatures == [brightness, gamma])
        #expect(store.selectedName == brightness.name)

        store.selectedName = "missing"
        #expect(store.selectedFeature == nil)
    }

    @Test
    func searchMatchesTitleNameAndAddress() {
        let features = [brightness, gamma, inputSource]
        let states = readyStates(for: features)
        let store = FeatureCatalogStore(features: features)

        store.updateSearchText("亮度", using: states)
        #expect(store.filteredFeatures == [brightness])

        store.updateSearchText("GAMMA", using: states)
        #expect(store.filteredFeatures == [gamma])
        #expect(store.selectedName == gamma.name)

        store.updateSearchText(" 0x40 ", using: states)
        #expect(store.filteredFeatures == [inputSource])
        #expect(store.selectedName == inputSource.name)
        #expect(store.hasSearchQuery)

        store.updateSearchText("not-present", using: states)
        #expect(store.filteredFeatures.isEmpty)
        #expect(store.selectedName == inputSource.name)
    }

    @Test
    func categoryFilteringStillAppliesSearchText() {
        let store = FeatureCatalogStore(features: [brightness, gamma, inputSource])
        store.searchText = "0x"

        #expect(store.filteredFeatures(in: .picture) == [brightness])
        #expect(store.filteredFeatures(in: .gaming) == [gamma])
        #expect(store.filteredFeatures(in: .inputAndAudio) == [inputSource])
        #expect(store.filteredFeatures(in: .color).isEmpty)
    }

    @Test
    func populatedCategoriesIgnoreProbeStates() {
        let features = [pixelOrbiting, inputSource, brightness]
        let store = FeatureCatalogStore(features: features)
        let states = FeatureStateStore()
        let expected: [FeatureCategory] = [.picture, .inputAndAudio, .panelCare]

        #expect(store.populatedCategories == expected)

        states.beginProbe(features: features)
        #expect(store.populatedCategories == expected)

        states.recordProbe(.ready(TestFixtures.value()), for: brightness, completed: 1)
        states.recordProbe(.unsupported, for: inputSource, completed: 2)
        states.recordProbe(.ready(TestFixtures.value(maximum: 0)), for: pixelOrbiting, completed: 3)
        #expect(store.populatedCategories == expected)
    }

    @Test
    func searchUsesGlobalResultsAndClearingRestoresCategory() {
        let features = [brightness, gamma, inputSource]
        let states = readyStates(for: features)
        let store = FeatureCatalogStore(features: features)

        #expect(store.visibleFeatures(using: states) == [brightness])

        store.updateSearchText("gamma", using: states)
        #expect(store.visibleFeatures(using: states) == [gamma])
        #expect(store.selectedName == gamma.name)

        store.updateSearchText("", using: states)
        #expect(store.selectedCategory == .gaming)
        #expect(store.selectedName == gamma.name)
        #expect(store.visibleFeatures(using: states) == [gamma])
    }

    @Test
    func categorySelectionClearsSearchAndChoosesVisibleFeature() {
        let features = [brightness, gamma]
        let states = readyStates(for: features)
        let store = FeatureCatalogStore(features: features)
        store.isSearchPresented = true
        store.updateSearchText("gamma", using: states)

        store.selectCategory(.picture, using: states)

        #expect(store.selectedCategory == .picture)
        #expect(store.selectedName == brightness.name)
        #expect(store.searchText.isEmpty)
        #expect(!store.isSearchPresented)
    }

    @Test
    func emptySearchResultsPreserveRestorableSelection() {
        let features = [brightness, gamma]
        let states = readyStates(for: features)
        let store = FeatureCatalogStore(features: features)
        store.selectCategory(.gaming, using: states)

        store.updateSearchText("not-present", using: states)
        #expect(store.visibleFeatures(using: states).isEmpty)
        #expect(store.selectedName == gamma.name)

        store.updateSearchText("", using: states)
        #expect(store.selectedCategory == .gaming)
        #expect(store.selectedName == gamma.name)
    }

    @Test
    func loadingDoesNotClearSelection() {
        let features = [brightness, gamma]
        let states = readyStates(for: features)
        let store = FeatureCatalogStore(features: features)
        store.selectCategory(.gaming, using: states)

        states.beginProbe(features: features)
        states.recordProbe(.loading, for: gamma, completed: 0)
        store.reconcileSelection(using: states)

        #expect(store.selectedCategory == .gaming)
        #expect(store.selectedName == gamma.name)
    }

    @Test
    func reconciliationChoosesFirstVisibleFeatureWhenSelectionIsInvalid() {
        let states = readyStates(for: [brightness, gamma])
        let store = FeatureCatalogStore(features: [brightness, gamma])
        store.selectedCategory = .picture
        store.selectedName = gamma.name

        store.reconcileSelection(using: states)

        #expect(store.selectedName == brightness.name)
    }

    @Test
    func emptyCategoryRemainsSelectedWithoutJumping() {
        let states = readyStates(for: [brightness])
        let store = FeatureCatalogStore(features: [brightness, gamma])
        store.selectCategory(.gaming, using: states)

        #expect(store.selectedCategory == .gaming)
        #expect(store.selectedName == nil)
    }

    @Test
    func visibleFeatureCountReflectsProbedAdjustableFeaturesPerCategory() {
        let features = [brightness, gamma, inputSource, pixelOrbiting]
        let store = FeatureCatalogStore(features: features)
        let states = FeatureStateStore()
        states.beginProbe(features: features)
        states.recordProbe(.ready(TestFixtures.value()), for: brightness, completed: 1)
        states.recordProbe(.ready(TestFixtures.value()), for: gamma, completed: 2)
        states.recordProbe(.unsupported, for: inputSource, completed: 3)
        states.recordProbe(.ready(TestFixtures.value(maximum: 0)), for: pixelOrbiting, completed: 4)
        states.finishProbe(for: TestFixtures.displayID)

        #expect(store.visibleFeatureCount(in: .picture, using: states) == 1)
        #expect(store.visibleFeatureCount(in: .gaming, using: states) == 1)
        #expect(store.visibleFeatureCount(in: .inputAndAudio, using: states) == 0)
        #expect(store.visibleFeatureCount(in: .panelCare, using: states) == 0)
    }

    @Test
    func catalogIncludesSupportedActionsInCategoriesCountsAndSearch() {
        let pixelRefresh = AgonAction(name: "pixel-refresh", address: "e2:a0:36", value: 1)
        let store = FeatureCatalogStore(features: [brightness], actions: [pixelRefresh])
        let featureStates = readyStates(for: [brightness])
        let actionStates = ActionStateStore()
        actionStates.recordSupport(true, for: pixelRefresh)

        #expect(store.populatedCategories == [.picture, .panelCare])
        #expect(store.visibleItemCount(in: .picture, using: featureStates, actions: actionStates) == 1)
        #expect(store.visibleItemCount(in: .panelCare, using: featureStates, actions: actionStates) == 1)

        store.selectCategory(.panelCare, using: featureStates)
        #expect(store.visibleActions(using: actionStates) == [pixelRefresh])

        store.updateSearchText("e2:a0:36", using: featureStates)
        #expect(store.visibleActions(using: actionStates) == [pixelRefresh])

        store.updateSearchText("brightness", using: featureStates)
        #expect(store.visibleActions(using: actionStates).isEmpty)
    }

    private func readyStates(for features: [AgonFeature]) -> FeatureStateStore {
        let states = FeatureStateStore()
        states.beginProbe(features: features)
        for (index, feature) in features.enumerated() {
            states.recordProbe(.ready(TestFixtures.value()), for: feature, completed: index + 1)
        }
        states.finishProbe(for: TestFixtures.displayID)
        return states
    }
}
