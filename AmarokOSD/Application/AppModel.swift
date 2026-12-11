import Foundation
import Observation

@MainActor
@Observable
final class AppModel {
    @ObservationIgnored var client: AgonControlling?
    @ObservationIgnored var initializationError: AgonError?
    @ObservationIgnored let makeClient: () async throws -> AgonControlling
    let displayStore = DisplayStore()
    let catalogStore: FeatureCatalogStore
    let featureStore = FeatureStateStore()
    let draftStore = FeatureDraftStore()
    let alertStore = AlertStore()

    @ObservationIgnored var refreshTask: Task<Void, Never>?
    @ObservationIgnored var readTask: Task<Void, Never>?
    @ObservationIgnored var probeTask: Task<Void, Never>?
    @ObservationIgnored var writeTask: Task<Void, Never>?
    @ObservationIgnored var didStart = false

    init(
        client: AgonControlling?,
        features: [AgonFeature],
        initializationError: AgonError?,
        makeClient: @escaping () async throws -> AgonControlling
    ) {
        self.client = client
        self.initializationError = initializationError
        self.makeClient = makeClient
        catalogStore = FeatureCatalogStore(features: features)
    }
}
