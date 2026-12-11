import Foundation
import Testing
@testable import AmarokOSD

@MainActor
struct AppModelTests {
    private let brightness = TestFixtures.feature(name: "brightness", address: "0x10")
    private let contrast = TestFixtures.feature(name: "contrast", address: "0x12")
    private let primaryDisplay = AgonDisplay(
        id: "1",
        name: "Primary Display",
        location: "IOService:/test/1",
        vendorID: 0x1234,
        modelID: 0x0001,
        serialNumber: 1
    )
    private let secondaryDisplay = AgonDisplay(
        id: "2",
        name: "Secondary Display",
        location: "IOService:/test/2",
        vendorID: 0x1234,
        modelID: 0x0002,
        serialNumber: 2
    )

    @Test
    func refreshFromNoDisplaysAutomaticallyProbesDiscoveredDisplay() async {
        let controller = StubAgonController(displays: [])
        let model = makeModel(controller: controller)

        model.loadDisplays()
        await model.refreshTask?.value
        #expect(model.displayStore.displays.isEmpty)
        #expect(model.displayStore.selectedID == nil)

        await controller.setDisplays([primaryDisplay])
        model.refreshDisplays()
        await model.refreshTask?.value
        await model.probeTask?.value

        #expect(model.displayStore.selectedID == primaryDisplay.id)
        #expect(model.featureStore.state(for: brightness) == .ready(TestFixtures.value(current: 25)))
        #expect(await controller.probeCallCount == 2)
    }

    @Test
    func refreshKeepingSameProbedDisplayDoesNotReprobe() async {
        let controller = StubAgonController(displays: [primaryDisplay])
        let model = makeModel(controller: controller)

        model.loadDisplays()
        await model.refreshTask?.value
        await model.probeTask?.value
        #expect(await controller.probeCallCount == 2)

        model.refreshDisplays()
        await model.refreshTask?.value
        await model.probeTask?.value

        #expect(await controller.probeCallCount == 2)
        #expect(model.featureStore.state(for: brightness) == .ready(TestFixtures.value(current: 25)))
    }

    @Test
    func refreshToUncachedDisplayProbesAndCachedDisplayRestoresWithoutProbing() async {
        let controller = StubAgonController(displays: [primaryDisplay])
        let model = makeModel(controller: controller)

        model.loadDisplays()
        await model.refreshTask?.value
        await model.probeTask?.value
        #expect(await controller.probeCallCount == 2)

        await controller.setDisplays([secondaryDisplay])
        model.refreshDisplays()
        await model.refreshTask?.value
        await model.probeTask?.value

        #expect(model.displayStore.selectedID == secondaryDisplay.id)
        #expect(await controller.probeCallCount == 4)

        await controller.setDisplays([primaryDisplay])
        model.refreshDisplays()
        await model.refreshTask?.value
        await model.probeTask?.value

        #expect(model.displayStore.selectedID == primaryDisplay.id)
        #expect(await controller.probeCallCount == 4)
        #expect(model.featureStore.state(for: brightness) == .ready(TestFixtures.value(current: 25)))
    }

    @Test
    func overlappingWriteDoesNotCancelActiveWriteOrLockOutFutureWrites() async {
        let controller = StubAgonController(displays: [primaryDisplay], suspendsSet: true)
        let model = makeModel(controller: controller)

        model.loadDisplays()
        await model.refreshTask?.value
        await model.probeTask?.value

        model.set(40, for: brightness, confirmed: false)
        await controller.waitUntilSetStarted()
        #expect(model.featureStore.writingFeature == brightness.name)

        model.set(60, for: contrast, confirmed: false)
        #expect(model.featureStore.writingFeature == brightness.name)

        await controller.resumeSet()
        await model.writeTask?.value

        #expect(model.featureStore.writingFeature == nil)
        #expect(model.featureStore.state(for: brightness) == .ready(TestFixtures.value(current: 40)))
        #expect(await controller.setCallCount == 1)

        await controller.setSuspendsSet(false)
        model.set(70, for: contrast, confirmed: false)
        await model.writeTask?.value
        #expect(model.featureStore.state(for: contrast) == .ready(TestFixtures.value(current: 70)))
        #expect(await controller.setCallCount == 2)
    }

    @Test
    func writeCancelsActiveProbeSoStaleProbeCannotOverwriteWrite() async {
        let controller = StubAgonController(displays: [primaryDisplay])
        let model = makeModel(controller: controller)

        model.loadDisplays()
        await model.refreshTask?.value
        await model.probeTask?.value

        await controller.setSuspendsProbe(true)
        model.probeAllFeatures()
        await controller.waitUntilProbeStarted()
        #expect(model.featureStore.isProbing)

        model.set(55, for: brightness, confirmed: false)
        #expect(!model.featureStore.isProbing)

        await controller.resumeProbe()
        await model.writeTask?.value

        #expect(model.featureStore.state(for: brightness) == .ready(TestFixtures.value(current: 55)))
    }

    @Test
    func probeAndReadAreIgnoredWhileWriteIsInProgress() async {
        let controller = StubAgonController(displays: [primaryDisplay], suspendsSet: true)
        let model = makeModel(controller: controller)

        model.loadDisplays()
        await model.refreshTask?.value
        await model.probeTask?.value
        let probesBeforeWrite = await controller.probeCallCount

        model.set(45, for: brightness, confirmed: false)
        await controller.waitUntilSetStarted()

        model.probeAllFeatures()
        model.read(brightness)
        #expect(!model.featureStore.isProbing)
        #expect(model.featureStore.readingFeature == nil)

        await controller.resumeSet()
        await model.writeTask?.value

        #expect(await controller.probeCallCount == probesBeforeWrite)
        #expect(await controller.readCallCount == 0)
        #expect(model.featureStore.state(for: brightness) == .ready(TestFixtures.value(current: 45)))
    }

    @Test
    func applyPendingDraftsWritesMultipleFeaturesAndClearsDrafts() async {
        let controller = StubAgonController(displays: [primaryDisplay])
        let model = makeModel(controller: controller)

        model.loadDisplays()
        await model.refreshTask?.value
        await model.probeTask?.value

        model.setDraft(40, for: brightness)
        model.setDraft(65, for: contrast)
        #expect(model.draftStore.drafts.count == 2)

        model.applyPendingDrafts(confirmed: false)
        await model.writeTask?.value

        #expect(model.draftStore.drafts.isEmpty)
        #expect(model.featureStore.state(for: brightness) == .ready(TestFixtures.value(current: 40)))
        #expect(model.featureStore.state(for: contrast) == .ready(TestFixtures.value(current: 65)))
        #expect(await controller.setCallCount == 2)
    }

    private func makeModel(controller: StubAgonController) -> AppModel {
        AppModel(
            client: controller,
            features: [brightness, contrast],
            initializationError: nil,
            makeClient: { controller }
        )
    }
}

private actor StubAgonController: AgonControlling {
    private var displays: [AgonDisplay]
    private var values: [String: AgonValue] = [
        "brightness": TestFixtures.value(current: 25),
        "contrast": TestFixtures.value(current: 50)
    ]
    private var suspendsSet: Bool
    private var suspendsProbe = false
    private var setStartedContinuation: CheckedContinuation<Void, Never>?
    private var setResumeContinuation: CheckedContinuation<Void, Never>?
    private var setHasStarted = false
    private var probeStartedContinuation: CheckedContinuation<Void, Never>?
    private var probeResumeContinuation: CheckedContinuation<Void, Never>?
    private var probeHasStarted = false

    private(set) var probeCallCount = 0
    private(set) var readCallCount = 0
    private(set) var setCallCount = 0

    init(displays: [AgonDisplay], suspendsSet: Bool = false) {
        self.displays = displays
        self.suspendsSet = suspendsSet
    }

    func setDisplays(_ displays: [AgonDisplay]) {
        self.displays = displays
    }

    func setSuspendsSet(_ suspends: Bool) {
        suspendsSet = suspends
    }

    func setSuspendsProbe(_ suspends: Bool) {
        suspendsProbe = suspends
    }

    func waitUntilSetStarted() async {
        if setHasStarted { return }
        await withCheckedContinuation { continuation in
            setStartedContinuation = continuation
        }
    }

    func resumeSet() {
        setHasStarted = false
        setResumeContinuation?.resume()
        setResumeContinuation = nil
    }

    func waitUntilProbeStarted() async {
        if probeHasStarted { return }
        await withCheckedContinuation { continuation in
            probeStartedContinuation = continuation
        }
    }

    func resumeProbe() {
        probeHasStarted = false
        probeResumeContinuation?.resume()
        probeResumeContinuation = nil
    }

    nonisolated func invalidateDisplayConnections() {}

    func refresh() async throws -> [AgonDisplay] {
        displays
    }

    func read(displayID: String, feature: String) async throws -> AgonValue {
        readCallCount += 1
        return values[feature] ?? TestFixtures.value()
    }

    func set(displayID: String, feature: String, value: UInt16) async throws -> AgonValue {
        setCallCount += 1
        if suspendsSet {
            setHasStarted = true
            setStartedContinuation?.resume()
            setStartedContinuation = nil
            await withCheckedContinuation { continuation in
                setResumeContinuation = continuation
            }
        }
        let updated = TestFixtures.value(current: value)
        values[feature] = updated
        return updated
    }

    func probe(displayID: String, feature: String) async throws -> AgonProbe {
        probeCallCount += 1
        if suspendsProbe {
            probeHasStarted = true
            probeStartedContinuation?.resume()
            probeStartedContinuation = nil
            await withCheckedContinuation { continuation in
                probeResumeContinuation = continuation
            }
        }
        return AgonProbe(isSupported: true, value: values[feature] ?? TestFixtures.value())
    }
}
