import Foundation

extension AppModel {
    func cancelOperations() {
        refreshTask?.cancel()
        refreshTask = nil
        cancelRead()
        probeTask?.cancel()
        probeTask = nil
        writeTask?.cancel()
        writeTask = nil
        featureStore.cancelOperations()
    }

    func cancelRead() {
        readTask?.cancel()
        readTask = nil
        featureStore.cancelRead()
    }
}
