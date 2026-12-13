import Foundation

extension AppModel {
    func triggerAction(_ action: AgonAction, confirmed: Bool) {
        guard let client,
              let displayID = displayStore.selectedID,
              !isMutationInFlight else { return }

        guard !action.requiresConfirmation || confirmed else {
            alertStore.alert = AgonAlert(
                title: action.confirmationTitle,
                message: action.confirmationMessage
            )
            return
        }

        guard actionStore.beginTrigger(for: action) else { return }
        cancelRead()
        cancelValueSync()
        cancelProbe()

        actionTask = Task {
            do {
                try await client.triggerAction(displayID: displayID, action: action.name)
                guard !Task.isCancelled, displayStore.selectedID == displayID else { return }
                actionStore.finishTrigger(for: action)
                alertStore.alert = AgonAlert(
                    title: action.completedTitle,
                    message: action.completedMessage
                )
            } catch {
                guard !Task.isCancelled, displayStore.selectedID == displayID else { return }
                actionStore.finishTrigger(for: action)
                show(error)
            }
        }
    }

    func cancelAction() {
        actionTask?.cancel()
        actionTask = nil
        actionStore.cancelTrigger()
    }
}
