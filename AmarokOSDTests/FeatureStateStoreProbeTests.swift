import Testing
@testable import AmarokOSD

@MainActor
struct FeatureStateStoreProbeTests {
    @Test
    func reprobePreservesReadableContentUntilNewResultsArrive() {
        let brightness = TestFixtures.feature()
        let contrast = TestFixtures.feature(name: "contrast")
        let features = [brightness, contrast]
        let store = FeatureStateStore()
        let original = TestFixtures.value(current: 20)

        store.beginProbe(features: features)
        store.recordProbe(.ready(original), for: brightness, completed: 1)
        store.recordProbe(.failed("failed"), for: contrast, completed: 2)
        store.finishProbe(for: TestFixtures.displayID)

        store.beginProbe(features: features)

        #expect(store.state(for: brightness) == .ready(original))
        #expect(store.state(for: contrast) == .failed("failed"))
        #expect(store.visibleFeatures(from: features) == features)
        #expect(store.isProbing)
    }
}
