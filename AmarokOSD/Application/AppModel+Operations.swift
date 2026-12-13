import Foundation

extension AppModel {
    func cancelOperations() {
        refreshTask?.cancel()
        refreshTask = nil
        cancelRead()
        cancelValueSync()
        probeTask?.cancel()
        probeTask = nil
        writeTask?.cancel()
        writeTask = nil
        cancelAction()
        featureStore.cancelOperations()
    }

    func cancelRead() {
        readTask?.cancel()
        readTask = nil
        featureStore.cancelRead()
    }

    func cancelValueSync() {
        valueSyncTask?.cancel()
        valueSyncTask = nil
    }
}
