#if DEBUG
import Foundation

enum SimulatedAgonScenario: Sendable {
    case standard
    case multipleDisplays
    case noDisplays
    case noSupportedFeatures
    case readFailure
    case probeFailure
    case slowProbing
    case cancellableProbing

    static var current: Self {
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("-SimulatedMultipleDisplays") { return .multipleDisplays }
        if arguments.contains("-SimulatedNoDisplays") { return .noDisplays }
        if arguments.contains("-SimulatedNoSupportedFeatures") { return .noSupportedFeatures }
        if arguments.contains("-SimulatedReadFailure") { return .readFailure }
        if arguments.contains("-SimulatedProbeFailure") { return .probeFailure }
        if arguments.contains("-SimulatedSlowProbing") { return .slowProbing }
        if arguments.contains("-SimulatedCancellableProbing") { return .cancellableProbing }
        return .standard
    }
}

actor SimulatedAgonController: AgonControlling {
    private var displays: [AgonDisplay] {
        let primary = AgonDisplay(
            id: "1",
            name: "Simulated Display",
            location: "IOService:/simulation/display-1",
            vendorID: 0x1234,
            modelID: 0x5678,
            serialNumber: 42
        )
        guard scenario == .multipleDisplays else { return [primary] }
        return [
            primary,
            AgonDisplay(
                id: "2",
                name: "Second Simulated Display",
                location: "IOService:/simulation/display-2",
                vendorID: 0x1234,
                modelID: 0x5679,
                serialNumber: 43
            )
        ]
    }
    private let featureDefinitions: [String: AgonFeature]
    private let actionDefinitions: [String: AgonAction]
    private var values: [String: AgonValue]
    private let scenario: SimulatedAgonScenario

    init(
        features: [AgonFeature],
        actions: [AgonAction] = [],
        scenario: SimulatedAgonScenario = .current
    ) {
        self.scenario = scenario
        featureDefinitions = Dictionary(uniqueKeysWithValues: features.map { ($0.name, $0) })
        actionDefinitions = Dictionary(uniqueKeysWithValues: actions.map { ($0.name, $0) })
        values = SimulatedValueFactory.makeValues(for: features)
    }

    nonisolated func invalidateDisplayConnections() {}

    func refresh() async throws -> [AgonDisplay] {
        if scenario == .slowProbing {
            try await Task.sleep(for: .milliseconds(2_000))
        }
        return scenario == .noDisplays ? [] : displays
    }

    func read(displayID: String, feature: String) async throws -> AgonValue {
        if scenario == .readFailure {
            throw AgonError(kind: .transport, message: "仿真读取失败")
        }
        return try value(displayID: displayID, feature: feature)
    }

    func set(displayID: String, feature: String, value: UInt16) async throws -> AgonValue {
        let current = try self.value(displayID: displayID, feature: feature)
        guard let definition = featureDefinitions[feature], definition.canWrite(value, for: current) else {
            throw AgonError(kind: .valueAboveMaximum, message: "仿真值超出范围或不在可选值中")
        }
        let readback = AgonValue(
            current: value,
            maximum: current.maximum,
            namedValues: current.namedValues,
            capabilities: current.capabilities
        )
        values[feature] = readback
        return readback
    }

    func probe(displayID: String, feature: String) async throws -> AgonProbe {
        if scenario == .noSupportedFeatures {
            return AgonProbe(isSupported: false, value: nil)
        }
        if scenario == .probeFailure && feature == "brightness" {
            throw AgonError(kind: .transport, message: "仿真探测失败")
        }
        if scenario == .cancellableProbing {
            try await Task.sleep(for: .seconds(60))
        } else if scenario == .slowProbing {
            try await Task.sleep(for: .milliseconds(250))
        }
        return AgonProbe(isSupported: true, value: try value(displayID: displayID, feature: feature))
    }

    func isActionSupported(displayID: String, action: String) async throws -> Bool {
        guard displays.contains(where: { $0.id == displayID }) else {
            throw AgonError(kind: .displayNotFound, message: "仿真显示器不存在")
        }
        guard actionDefinitions[action] != nil else {
            throw AgonError(kind: .invalidArgument, message: "仿真操作不存在")
        }
        return scenario != .noSupportedFeatures
    }

    func triggerAction(displayID: String, action: String) async throws {
        guard displays.contains(where: { $0.id == displayID }) else {
            throw AgonError(kind: .displayNotFound, message: "仿真显示器不存在")
        }
        guard actionDefinitions[action] != nil else {
            throw AgonError(kind: .invalidArgument, message: "仿真操作不存在")
        }
    }

    private func value(displayID: String, feature: String) throws -> AgonValue {
        guard displays.contains(where: { $0.id == displayID }) else {
            throw AgonError(kind: .displayNotFound, message: "仿真显示器不存在")
        }
        guard let value = values[feature] else {
            throw AgonError(kind: .unsupportedFeature, message: "仿真功能不存在")
        }
        return value
    }
}
#endif
