import Foundation

@MainActor
enum AppFactory {
    static func make() -> AppModel {
        #if DEBUG
        if isSimulationRequested {
            return makeSimulated()
        }
        #endif

        var features: [AgonFeature] = []
        var actions: [AgonAction] = []
        var initializationError: AgonError?

        do {
            let repository = AgonFeatureRepository()
            features = try repository.loadFeatures()
            actions = try repository.loadActions()
        } catch {
            initializationError = AppModel.makeError(error)
        }

        return AppModel(
            client: nil,
            features: features,
            actions: actions,
            initializationError: initializationError,
            probeCache: DisplayProbeCache.makeDefault(),
            makeClient: { try await AgonClient.create() }
        )
    }
}
