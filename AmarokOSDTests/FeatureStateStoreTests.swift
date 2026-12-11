import Testing
@testable import AmarokOSD

@MainActor
struct FeatureStateStoreTests {
    private let feature = TestFixtures.feature()

    @Test
    func readFailureRestoresPreviousValue() {
        let store = FeatureStateStore()
        let original = TestFixtures.value(current: 20)
        store.beginProbe(features: [feature])
        store.recordProbe(.ready(original), for: feature, completed: 1)
        store.finishProbe(for: TestFixtures.displayID)

        #expect(store.beginRead(for: feature) == original)
        #expect(store.readingFeature == feature.name)
        store.failRead(
            for: feature,
            displayID: TestFixtures.displayID,
            previousValue: original,
            failure: .failed("failed")
        )

        #expect(store.state(for: feature) == .ready(original))
        #expect(store.readingFeature == nil)
    }

    @Test
    func readFailureWithoutPreviousValueUsesFailureState() {
        let store = FeatureStateStore()
        #expect(store.beginRead(for: feature) == nil)
        #expect(store.state(for: feature) == .loading)

        store.failRead(
            for: feature,
            displayID: TestFixtures.displayID,
            previousValue: nil,
            failure: .failed("failed")
        )

        #expect(store.state(for: feature) == .failed("failed"))
        #expect(store.readingFeature == nil)
    }

    @Test
    func staleReadCompletionIsIgnored() {
        let store = FeatureStateStore()
        let otherFeature = TestFixtures.feature(name: "contrast")
        _ = store.beginRead(for: feature)
        store.finishRead(TestFixtures.value(), for: otherFeature, displayID: TestFixtures.displayID)

        #expect(store.state(for: feature) == .loading)
        #expect(store.readingFeature == feature.name)

        store.cancelRead()
        #expect(store.state(for: feature) == .idle)
        #expect(store.readingFeature == nil)
    }

    @Test
    func probeCompletionAndCancellation() {
        let store = FeatureStateStore()
        let otherFeature = TestFixtures.feature(name: "contrast")
        let value = TestFixtures.value()
        store.beginProbe(features: [feature, otherFeature])
        store.recordProbe(.ready(value), for: feature, completed: 1)

        #expect(store.isProbing)
        #expect(store.completedProbes == 1)

        store.cancelProbe()
        #expect(!store.isProbing)
        #expect(store.completedProbes == 0)
        #expect(store.state(for: feature) == .ready(value))
        #expect(store.state(for: otherFeature) == .idle)

        store.recordProbe(.ready(value), for: otherFeature, completed: 2)
        #expect(store.state(for: otherFeature) == .idle)
        #expect(store.completedProbes == 0)
    }

    @Test
    func completedProbeCanBeRestoredFromCache() {
        let store = FeatureStateStore()
        let value = TestFixtures.value()
        store.beginProbe(features: [feature])
        store.recordProbe(.ready(value), for: feature, completed: 1)
        store.finishProbe(for: TestFixtures.displayID)
        store.reset()

        #expect(store.restoreCachedProbe(for: TestFixtures.displayID))
        #expect(store.state(for: feature) == .ready(value))
        #expect(!store.restoreCachedProbe(for: "another-display"))
    }

    @Test
    func incompleteProbeCacheIsNotRestored() {
        let store = FeatureStateStore()
        store.beginProbe(features: [feature])
        store.finishProbe(for: TestFixtures.displayID)
        store.reset()

        #expect(!store.restoreCachedProbe(for: TestFixtures.displayID))
        #expect(store.state(for: feature) == .idle)
    }

    @Test
    func successfulReadUpdatesProbeCache() {
        let store = FeatureStateStore()
        let original = TestFixtures.value(current: 20)
        let updated = TestFixtures.value(current: 40)
        store.beginProbe(features: [feature])
        store.recordProbe(.ready(original), for: feature, completed: 1)
        store.finishProbe(for: TestFixtures.displayID)

        #expect(store.beginRead(for: feature) == original)
        store.finishRead(updated, for: feature, displayID: TestFixtures.displayID)
        store.reset()
        #expect(store.restoreCachedProbe(for: TestFixtures.displayID))
        #expect(store.state(for: feature) == .ready(updated))
    }

    @Test
    func onlyOneWriteCanBeginAtATime() {
        let store = FeatureStateStore()
        let otherFeature = TestFixtures.feature(name: "contrast")

        #expect(store.beginWrite(for: feature))
        #expect(!store.beginWrite(for: otherFeature))
        store.failWrite(for: otherFeature)
        #expect(store.writingFeature == feature.name)

        let value = TestFixtures.value(current: 40)
        store.finishWrite(value, for: feature, displayID: TestFixtures.displayID)
        #expect(store.writingFeature == nil)
        #expect(store.state(for: feature) == .ready(value))
        #expect(store.beginWrite(for: otherFeature))

        store.cancelWrite()
        #expect(store.writingFeature == nil)
    }

    @Test
    func visibleFeaturesRequireReadyAdjustableValues() {
        let store = FeatureStateStore()
        let fixedFeature = TestFixtures.feature(name: "fixed")
        let namedFeature = TestFixtures.feature(
            name: "game-mode",
            namedValues: [AgonNamedValue(name: "standard", value: 0)]
        )
        let unsupportedFeature = TestFixtures.feature(name: "unsupported")
        let failedFeature = TestFixtures.feature(name: "failed")
        let features = [feature, fixedFeature, namedFeature, unsupportedFeature, failedFeature]
        store.beginProbe(features: features)
        store.recordProbe(.ready(TestFixtures.value()), for: feature, completed: 1)
        store.recordProbe(.ready(TestFixtures.value(maximum: 0)), for: fixedFeature, completed: 2)
        store.recordProbe(.ready(TestFixtures.value()), for: namedFeature, completed: 3)
        store.recordProbe(.unsupported, for: unsupportedFeature, completed: 4)
        store.recordProbe(.failed("failed"), for: failedFeature, completed: 5)

        #expect(store.visibleFeatures(from: features) == [feature, namedFeature, failedFeature])
    }

    @Test
    func cancelOperationsClearsTransientState() {
        let store = FeatureStateStore()
        store.beginProbe(features: [feature])
        _ = store.beginRead(for: feature)
        #expect(store.beginWrite(for: feature))

        store.cancelOperations()

        #expect(store.readingFeature == nil)
        #expect(store.writingFeature == nil)
        #expect(!store.isProbing)
        #expect(store.completedProbes == 0)
        #expect(store.state(for: feature) == .idle)
    }
}
