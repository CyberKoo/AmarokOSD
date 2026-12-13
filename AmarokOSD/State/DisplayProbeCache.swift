import Foundation

@MainActor
final class DisplayProbeCache {
    struct RestoredProbe: Equatable, Sendable {
        let features: [String: AgonFeatureState]
        let actions: [String: AgonActionState]
    }

    private static let currentSchemaVersion = 3

    private let fileURL: URL
    private let fileManager: FileManager
    private var document: CacheDocument
    private var hasLoadedFromDisk = false

    init(fileURL: URL, fileManager: FileManager = .default) {
        self.fileURL = fileURL
        self.fileManager = fileManager
        document = CacheDocument(version: Self.currentSchemaVersion, models: [:])
    }

    static func makeDefault(fileManager: FileManager = .default) -> DisplayProbeCache? {
        guard let baseURL = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            return nil
        }
        let fileURL = baseURL
            .appendingPathComponent("AmarokOSD", isDirectory: true)
            .appendingPathComponent("display-probe-cache.json", isDirectory: false)
        return DisplayProbeCache(fileURL: fileURL, fileManager: fileManager)
    }

    func load(
        for display: AgonDisplay,
        catalogFeatures: [AgonFeature],
        catalogActions: [AgonAction] = []
    ) -> RestoredProbe? {
        ensureLoaded()
        guard let entry = document.models[Self.modelCacheKey(for: display)] else {
            return nil
        }
        let expectedFeatures = Self.catalogSignature(for: catalogFeatures)
        let expectedActions = Self.actionCatalogSignature(for: catalogActions)
        guard entry.catalogFeatures == expectedFeatures,
              entry.catalogActions == expectedActions else {
            return nil
        }

        let restoredFeatures = entry.features.mapValues(\.featureState)
        let supportedActions = Set(entry.supportedActions)
        let restoredActions = Dictionary(
            uniqueKeysWithValues: catalogActions.map { action in
                (action.name, supportedActions.contains(action.name) ? AgonActionState.supported : .unsupported)
            }
        )
        guard restoredFeatures.values.contains(where: Self.isReady)
                || restoredActions.values.contains(.supported) else {
            return nil
        }
        return RestoredProbe(features: restoredFeatures, actions: restoredActions)
    }

    func save(
        states: [String: AgonFeatureState],
        actionStates: [String: AgonActionState] = [:],
        for display: AgonDisplay,
        catalogFeatures: [AgonFeature],
        catalogActions: [AgonAction] = []
    ) {
        guard states.values.allSatisfy({ $0 != .loading && $0 != .idle }) else {
            return
        }

        ensureLoaded()
        var cachedFeatures: [String: CachedFeatureState] = [:]
        cachedFeatures.reserveCapacity(states.count)
        for (name, state) in states {
            if let cached = CachedFeatureState(state) {
                cachedFeatures[name] = cached
            }
        }
        let supportedActions = catalogActions
            .filter { actionStates[$0.name] == .supported }
            .map(\.name)
            .sorted()
        guard cachedFeatures.values.contains(where: { $0.kind == .ready })
                || !supportedActions.isEmpty else {
            return
        }

        document.models[Self.modelCacheKey(for: display)] = CachedModelProbe(
            catalogFeatures: Self.catalogSignature(for: catalogFeatures),
            catalogActions: Self.actionCatalogSignature(for: catalogActions),
            features: cachedFeatures,
            supportedActions: supportedActions,
            updatedAt: Date()
        )
        persist()
    }

    func updateFeature(_ featureName: String, value: AgonValue, for display: AgonDisplay) {
        ensureLoaded()
        let key = Self.modelCacheKey(for: display)
        guard var entry = document.models[key] else {
            return
        }
        entry.features[featureName] = CachedFeatureState(.ready(value))
        entry.updatedAt = Date()
        document.models[key] = entry
        persist()
    }

    private func ensureLoaded() {
        guard !hasLoadedFromDisk else { return }
        hasLoadedFromDisk = true

        guard let data = try? Data(contentsOf: fileURL) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let decoded = try? decoder.decode(CacheDocument.self, from: data),
              decoded.version == Self.currentSchemaVersion else {
            return
        }
        document = decoded
    }

    private func persist() {
        let directory = fileURL.deletingLastPathComponent()
        do {
            try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(document)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            // Cache persistence is best-effort; probing remains authoritative on failure.
        }
    }

    private static func catalogSignature(for features: [AgonFeature]) -> [String] {
        features
            .map { feature in
                let values = feature.namedValues
                    .map { "\($0.name)=\($0.value)" }
                    .joined(separator: ",")
                return "\(feature.name)|\(feature.supportPath.rawValue)|\(values)"
            }
            .sorted()
    }

    private static func actionCatalogSignature(for actions: [AgonAction]) -> [String] {
        actions
            .map { "\($0.name)|\($0.address)|\($0.value)" }
            .sorted()
    }

    private static func isReady(_ state: AgonFeatureState) -> Bool {
        if case .ready = state {
            return true
        }
        return false
    }

    private static func modelCacheKey(for display: AgonDisplay) -> String {
        let vendor = hexCode(display.vendorID)
        let model = hexCode(display.modelID)
        let normalizedName = display.name.trimmingCharacters(in: .whitespacesAndNewlines)
        return "\(vendor):\(model):\(normalizedName)"
    }

    private static func hexCode(_ value: UInt32) -> String {
        let hex = String(value, radix: 16).uppercased()
        return String(repeating: "0", count: max(0, 4 - hex.count)) + hex
    }
}

private struct CacheDocument: Codable {
    let version: Int
    var models: [String: CachedModelProbe]
}

private struct CachedModelProbe: Codable {
    let catalogFeatures: [String]
    let catalogActions: [String]
    var features: [String: CachedFeatureState]
    var supportedActions: [String]
    var updatedAt: Date
}

private struct CachedFeatureState: Codable {
    enum Kind: String, Codable {
        case ready
        case unsupported
    }

    let kind: Kind
    let value: CachedValue?

    init?(_ state: AgonFeatureState) {
        switch state {
        case .ready(let value):
            kind = .ready
            self.value = CachedValue(value)
        case .unsupported:
            kind = .unsupported
            value = nil
        case .idle, .loading, .failed:
            return nil
        }
    }

    var featureState: AgonFeatureState {
        switch kind {
        case .ready:
            if let value {
                return .ready(value.agonValue)
            }
            return .unsupported
        case .unsupported:
            return .unsupported
        }
    }
}

private struct CachedValue: Codable {
    let current: UInt16
    let maximum: UInt16
    let namedValues: [CachedNamedValue]
    let capabilities: [UInt8]

    init(_ value: AgonValue) {
        current = value.current
        maximum = value.maximum
        namedValues = value.namedValues.map(CachedNamedValue.init)
        capabilities = value.capabilities
    }

    var agonValue: AgonValue {
        AgonValue(
            current: current,
            maximum: maximum,
            namedValues: namedValues.map(\.agonNamedValue),
            capabilities: capabilities
        )
    }
}

private struct CachedNamedValue: Codable {
    let name: String
    let value: UInt16

    init(_ namedValue: AgonNamedValue) {
        name = namedValue.name
        value = namedValue.value
    }

    var agonNamedValue: AgonNamedValue {
        AgonNamedValue(name: name, value: value)
    }
}
