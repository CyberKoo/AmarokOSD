import Foundation

struct AgonFeatureRepository {
    func loadFeatures() throws -> [AgonFeature] {
        try AgonClient.featureDefinitions()
    }

    func loadActions() throws -> [AgonAction] {
        try AgonClient.actionDefinitions()
    }
}
