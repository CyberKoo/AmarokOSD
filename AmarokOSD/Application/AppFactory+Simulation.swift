#if DEBUG
import SwiftUI

@MainActor
extension AppFactory {
    static var isSimulationRequested: Bool {
        ProcessInfo.processInfo.arguments.contains("-SimulatedUI")
    }

    static var isReduceTransparencyRequested: Bool {
        ProcessInfo.processInfo.arguments.contains("-SimulatedReduceTransparency")
    }

    static var isIncreaseContrastRequested: Bool {
        ProcessInfo.processInfo.arguments.contains("-SimulatedIncreaseContrast")
    }

    static var isLargeTextRequested: Bool {
        ProcessInfo.processInfo.arguments.contains("-SimulatedLargeText")
    }

    static var simulatedColorScheme: ColorScheme? {
        if ProcessInfo.processInfo.arguments.contains("-SimulatedDarkAppearance") { return .dark }
        if ProcessInfo.processInfo.arguments.contains("-SimulatedLightAppearance") { return .light }
        return nil
    }

    static func makeSimulated(scenario: SimulatedAgonScenario = .current) -> AppModel {
        let features = SimulatedValueFactory.makeFeatures()
        let actions = SimulatedValueFactory.makeActions()
        let model = AppModel(
            client: SimulatedAgonController(features: features, actions: actions, scenario: scenario),
            features: features,
            actions: actions,
            initializationError: nil,
            makeClient: { SimulatedAgonController(features: features, actions: actions, scenario: scenario) }
        )
        if ProcessInfo.processInfo.arguments.contains("-SimulatedSearchGamma") {
            model.catalogStore.searchText = "gamma"
        } else if ProcessInfo.processInfo.arguments.contains("-SimulatedSearchEmpty") {
            model.catalogStore.searchText = "no-such-feature"
        }
        return model
    }
}
#endif
