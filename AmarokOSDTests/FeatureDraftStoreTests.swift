import Testing
@testable import AmarokOSD

@MainActor
struct FeatureDraftStoreTests {
    private let brightness = TestFixtures.feature(name: "brightness", address: "0x10")
    private let contrast = TestFixtures.feature(name: "contrast", address: "0x12")
    private let gamma = TestFixtures.feature(
        name: "gamma",
        address: "0x32",
        namedValues: [
            AgonNamedValue(name: "gamma1", value: 0),
            AgonNamedValue(name: "gamma2", value: 1),
            AgonNamedValue(name: "gamma3", value: 2),
            AgonNamedValue(name: "gamma4", value: 3),
            AgonNamedValue(name: "gamma5", value: 4)
        ]
    )

    @Test
    func settingDraftBackToCurrentValueClearsDirtyState() {
        let store = FeatureDraftStore()
        let current = TestFixtures.value(current: 25)

        store.setDraft(40, for: brightness, current: current)
        #expect(store.isDirty(brightness, current: current))
        #expect(store.value(for: brightness, current: current) == 40)

        store.setDraft(25, for: brightness, current: current)
        #expect(!store.isDirty(brightness, current: current))
        #expect(store.drafts.isEmpty)
    }

    @Test
    func pendingChangesFollowCatalogOrderAndValidateWritableValues() {
        let states = FeatureStateStore()
        let features = [brightness, contrast, gamma]
        states.beginProbe(features: features)
        states.recordProbe(.ready(TestFixtures.value(current: 25)), for: brightness, completed: 1)
        states.recordProbe(.ready(TestFixtures.value(current: 50)), for: contrast, completed: 2)
        states.recordProbe(.ready(TestFixtures.value(current: 2)), for: gamma, completed: 3)
        states.finishProbe(for: TestFixtures.displayID)

        let drafts = FeatureDraftStore()
        drafts.setDraft(3, for: gamma, current: TestFixtures.value(current: 2))
        drafts.setDraft(60, for: brightness, current: TestFixtures.value(current: 25))
        drafts.setDraft(999, for: contrast, current: TestFixtures.value(current: 50))

        let pending = drafts.pendingChanges(in: features, featureStates: states)
        #expect(pending == [
            PendingFeatureChange(feature: brightness, value: 60),
            PendingFeatureChange(feature: gamma, value: 3)
        ])
    }

    @Test
    func reconcileRemovesDraftsMatchingUpdatedHardwareValues() {
        let states = FeatureStateStore()
        states.beginProbe(features: [brightness, contrast])
        states.recordProbe(.ready(TestFixtures.value(current: 40)), for: brightness, completed: 1)
        states.recordProbe(.ready(TestFixtures.value(current: 50)), for: contrast, completed: 2)
        states.finishProbe(for: TestFixtures.displayID)

        let drafts = FeatureDraftStore()
        drafts.setDraft(40, for: brightness, current: TestFixtures.value(current: 25))
        drafts.setDraft(65, for: contrast, current: TestFixtures.value(current: 50))

        drafts.reconcile(with: states)
        #expect(drafts.drafts == ["contrast": 65])
    }

    @Test
    func featureControlStyleSelectsAppropriateWidgetByDomainAndCount() {
        let toggleFeature = TestFixtures.feature(name: "adaptive-sync")
        #expect(toggleFeature.controlStyle(for: TestFixtures.value(current: 0, maximum: 1)) == .toggle)
        #expect(brightness.controlStyle(for: TestFixtures.value(current: 25, maximum: 100)) == .slider(maximum: 100))

        let shortEnum = TestFixtures.feature(
            name: "game-mode",
            namedValues: [
                AgonNamedValue(name: "standard", value: 0),
                AgonNamedValue(name: "fps", value: 1),
                AgonNamedValue(name: "rts", value: 2)
            ]
        )
        if case .segmented(let values, _) = shortEnum.controlStyle(for: TestFixtures.value()) {
            #expect(values.count == 3)
        } else {
            Issue.record("Expected segmented control for 3 short named values")
        }

        if case .optionGrid(let values, _) = gamma.controlStyle(for: TestFixtures.value()) {
            #expect(values.count == 5)
        } else {
            Issue.record("Expected option grid for 5 named values")
        }

        let longEnum = TestFixtures.feature(
            name: "display-scaling",
            namedValues: (0..<10).map { AgonNamedValue(name: "mode-\($0)", value: UInt16($0)) }
        )
        if case .menu(let values, _) = longEnum.controlStyle(for: TestFixtures.value()) {
            #expect(values.count == 10)
        } else {
            Issue.record("Expected menu picker for 10 named values")
        }
    }

    @Test
    func colorCategorySplitsIntoSemanticSections() {
        let gamut = TestFixtures.feature(name: "color-gamut")
        let satRed = TestFixtures.feature(name: "saturation-red")
        let hueRed = TestFixtures.feature(name: "hue-red")
        let sections = FeatureSection.sections(
            for: [gamut, satRed, hueRed],
            category: .color,
            isSearching: false
        )

        #expect(sections.map(\.title) == ["色域", "六轴饱和度", "六轴色相"])
    }
}
