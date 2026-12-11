#if DEBUG
import Testing
@testable import AmarokOSD

struct SimulatedAgonControllerTests {
    @Test
    func refreshReturnsSimulatedDisplay() async throws {
        let controller = SimulatedAgonController(features: SimulatedValueFactory.makeFeatures())
        let displays = try await controller.refresh()

        #expect(displays.count == 1)
        #expect(displays.first?.id == TestFixtures.displayID)
        #expect(displays.first?.name == "Simulated Display")
    }

    @Test
    func numericReadAndWriteRoundTrip() async throws {
        let controller = SimulatedAgonController(features: SimulatedValueFactory.makeFeatures())
        let initial = try await controller.read(displayID: TestFixtures.displayID, feature: "brightness")
        #expect(initial.current == 25)
        #expect(initial.maximum == 100)

        let written = try await controller.set(
            displayID: TestFixtures.displayID,
            feature: "brightness",
            value: 40
        )
        #expect(written.current == 40)

        let readback = try await controller.read(displayID: TestFixtures.displayID, feature: "brightness")
        #expect(readback.current == 40)
    }

    @Test
    func namedReadAndWriteRoundTrip() async throws {
        let controller = SimulatedAgonController(features: SimulatedValueFactory.makeFeatures())
        let written = try await controller.set(
            displayID: TestFixtures.displayID,
            feature: "game-mode",
            value: 2
        )
        #expect(written.current == 2)
        #expect(written.namedValues.map(\.value) == [0, 1, 2, 3])

        let readback = try await controller.read(displayID: TestFixtures.displayID, feature: "game-mode")
        #expect(readback.current == 2)
    }

    @Test
    func outOfRangeWriteIsRejected() async {
        let controller = SimulatedAgonController(features: SimulatedValueFactory.makeFeatures())

        do {
            _ = try await controller.set(
                displayID: TestFixtures.displayID,
                feature: "brightness",
                value: 101
            )
            Issue.record("Expected out-of-range write to fail")
        } catch let error as AgonError {
            #expect(error.kind == .valueAboveMaximum)
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test
    func probeReturnsSupportedFeatureAndValue() async throws {
        let controller = SimulatedAgonController(features: SimulatedValueFactory.makeFeatures())
        let probe = try await controller.probe(displayID: TestFixtures.displayID, feature: "gamma")

        #expect(probe.isSupported)
        #expect(probe.value?.current == 2)
        #expect(probe.value?.capabilities == [0, 1, 2, 3, 4])
    }

    @Test
    func unknownDisplayIsRejected() async {
        let controller = SimulatedAgonController(features: SimulatedValueFactory.makeFeatures())

        do {
            _ = try await controller.read(displayID: "missing", feature: "brightness")
            Issue.record("Expected unknown display to fail")
        } catch let error as AgonError {
            #expect(error.kind == .displayNotFound)
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test
    func unknownFeatureIsRejected() async {
        let controller = SimulatedAgonController(features: SimulatedValueFactory.makeFeatures())

        do {
            _ = try await controller.read(displayID: TestFixtures.displayID, feature: "missing")
            Issue.record("Expected unknown feature to fail")
        } catch let error as AgonError {
            #expect(error.kind == .unsupportedFeature)
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }
}
#endif
