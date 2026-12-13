import Foundation
import Testing
@testable import AmarokOSD

@MainActor
struct DisplayProbeCacheTests {
    private let brightness = TestFixtures.feature(name: "brightness", address: "0x10")
    private let contrast = TestFixtures.feature(name: "contrast", address: "0x12")
    private let sharpness = TestFixtures.feature(name: "sharpness", address: "0x87")

    private let displayA = AgonDisplay(
        id: "1",
        name: "AG326UZD2",
        location: "IOService:/port-1",
        vendorID: 0x05E3,
        modelID: 0xA627,
        serialNumber: 7588
    )

    private let sameModelDifferentUnit = AgonDisplay(
        id: "99",
        name: "AG326UZD2",
        location: "IOService:/port-2",
        vendorID: 0x05E3,
        modelID: 0xA627,
        serialNumber: 9001
    )

    private let differentModel = AgonDisplay(
        id: "2",
        name: "AG276QZD2",
        location: "IOService:/port-2",
        vendorID: 0x05E3,
        modelID: 0x2762,
        serialNumber: 1234
    )

    @Test
    func savesAndRestoresModelCacheAcrossInstances() throws {
        let (directory, fileURL) = try makeTempCacheLocation()
        defer { try? FileManager.default.removeItem(at: directory) }

        let brightnessValue = AgonValue(
            current: 30,
            maximum: 100,
            namedValues: [AgonNamedValue(name: "warm", value: 1)],
            capabilities: [0x01, 0x02]
        )
        let features = [brightness, contrast]

        let writer = DisplayProbeCache(fileURL: fileURL)
        writer.save(
            states: [
                brightness.name: .ready(brightnessValue),
                contrast.name: .unsupported
            ],
            for: displayA,
            catalogFeatures: features
        )

        let reader = DisplayProbeCache(fileURL: fileURL)
        let restored = reader.load(for: sameModelDifferentUnit, catalogFeatures: features)
        #expect(restored?.features[brightness.name] == .ready(brightnessValue))
        #expect(restored?.features[contrast.name] == .unsupported)
        #expect(reader.load(for: differentModel, catalogFeatures: features) == nil)
    }

    @Test
    func catalogChangeInvalidatesCachedModel() throws {
        let (directory, fileURL) = try makeTempCacheLocation()
        defer { try? FileManager.default.removeItem(at: directory) }

        let writer = DisplayProbeCache(fileURL: fileURL)
        writer.save(
            states: [
                brightness.name: .ready(TestFixtures.value(current: 30)),
                contrast.name: .unsupported
            ],
            for: displayA,
            catalogFeatures: [brightness, contrast]
        )

        let reader = DisplayProbeCache(fileURL: fileURL)
        #expect(reader.load(for: displayA, catalogFeatures: [brightness, contrast, sharpness]) == nil)
    }

    @Test
    func catalogMetadataChangeInvalidatesCachedModel() throws {
        let (directory, fileURL) = try makeTempCacheLocation()
        defer { try? FileManager.default.removeItem(at: directory) }

        let oldEcoMode = TestFixtures.feature(
            name: "eco-mode",
            address: "f8:e1:11",
            namedValues: [AgonNamedValue(name: "standard", value: 0)],
            supportPath: .notApplicable
        )
        let newEcoMode = TestFixtures.feature(
            name: "eco-mode",
            address: "f8:e1:11",
            namedValues: [AgonNamedValue(name: "standard", value: 0)],
            supportPath: .maximum
        )

        let writer = DisplayProbeCache(fileURL: fileURL)
        writer.save(
            states: [oldEcoMode.name: .ready(TestFixtures.value(current: 0, maximum: 6))],
            for: displayA,
            catalogFeatures: [oldEcoMode]
        )

        let reader = DisplayProbeCache(fileURL: fileURL)
        #expect(reader.load(for: displayA, catalogFeatures: [newEcoMode]) == nil)
    }

    @Test
    func doesNotPersistIncompleteOrAllFailedProbes() throws {
        let (directory, fileURL) = try makeTempCacheLocation()
        defer { try? FileManager.default.removeItem(at: directory) }

        let features = [brightness, contrast]
        let cache = DisplayProbeCache(fileURL: fileURL)

        cache.save(
            states: [brightness.name: .ready(TestFixtures.value()), contrast.name: .loading],
            for: displayA,
            catalogFeatures: features
        )
        #expect(DisplayProbeCache(fileURL: fileURL).load(for: displayA, catalogFeatures: features) == nil)

        cache.save(
            states: [brightness.name: .failed("timeout"), contrast.name: .unsupported],
            for: displayA,
            catalogFeatures: features
        )
        #expect(DisplayProbeCache(fileURL: fileURL).load(for: displayA, catalogFeatures: features) == nil)
    }

    @Test
    func updateFeaturePersistsLatestValueOnlyForExistingModelEntry() throws {
        let (directory, fileURL) = try makeTempCacheLocation()
        defer { try? FileManager.default.removeItem(at: directory) }

        let features = [brightness, contrast]
        let cache = DisplayProbeCache(fileURL: fileURL)

        cache.updateFeature(brightness.name, value: TestFixtures.value(current: 80), for: displayA)
        #expect(DisplayProbeCache(fileURL: fileURL).load(for: displayA, catalogFeatures: features) == nil)

        cache.save(
            states: [
                brightness.name: .ready(TestFixtures.value(current: 30)),
                contrast.name: .ready(TestFixtures.value(current: 50))
            ],
            for: displayA,
            catalogFeatures: features
        )
        cache.updateFeature(brightness.name, value: TestFixtures.value(current: 75), for: displayA)

        let reloaded = DisplayProbeCache(fileURL: fileURL).load(for: displayA, catalogFeatures: features)
        #expect(reloaded?.features[brightness.name] == .ready(TestFixtures.value(current: 75)))
        #expect(reloaded?.features[contrast.name] == .ready(TestFixtures.value(current: 50)))
    }

    @Test
    func corruptedCacheFileFallsBackCleanlyAndCanBeOverwritten() throws {
        let (directory, fileURL) = try makeTempCacheLocation()
        defer { try? FileManager.default.removeItem(at: directory) }

        try Data("not-valid-json".utf8).write(to: fileURL)
        let features = [brightness]

        let cache = DisplayProbeCache(fileURL: fileURL)
        #expect(cache.load(for: displayA, catalogFeatures: features) == nil)

        cache.save(
            states: [brightness.name: .ready(TestFixtures.value(current: 42))],
            for: displayA,
            catalogFeatures: features
        )
        let reloaded = DisplayProbeCache(fileURL: fileURL).load(for: displayA, catalogFeatures: features)
        #expect(reloaded?.features[brightness.name] == .ready(TestFixtures.value(current: 42)))
    }

    @Test
    func savesAndRestoresSupportedActionsAndInvalidatesOnActionCatalogChange() throws {
        let (directory, fileURL) = try makeTempCacheLocation()
        defer { try? FileManager.default.removeItem(at: directory) }

        let pixelRefresh = AgonAction(name: "pixel-refresh", address: "e2:a0:36", value: 1)
        let features = [brightness]
        let actions = [pixelRefresh]

        let writer = DisplayProbeCache(fileURL: fileURL)
        writer.save(
            states: [brightness.name: .ready(TestFixtures.value(current: 30))],
            actionStates: [pixelRefresh.name: .supported],
            for: displayA,
            catalogFeatures: features,
            catalogActions: actions
        )

        let reader = DisplayProbeCache(fileURL: fileURL)
        let restored = reader.load(for: displayA, catalogFeatures: features, catalogActions: actions)
        #expect(restored?.actions[pixelRefresh.name] == .supported)

        let changedAction = AgonAction(name: "pixel-refresh", address: "e2:a0:36", value: 2)
        #expect(reader.load(for: displayA, catalogFeatures: features, catalogActions: [changedAction]) == nil)
    }

    private func makeTempCacheLocation() throws -> (URL, URL) {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("AmarokOSD-CacheTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return (directory, directory.appendingPathComponent("display-probe-cache.json"))
    }
}
