import Observation

@MainActor
@Observable
final class ActionStateStore {
    private(set) var states: [String: AgonActionState] = [:]
    private(set) var triggeringAction: String?
    @ObservationIgnored private var probeCache: [String: [String: AgonActionState]] = [:]

    func reset() {
        states = [:]
        triggeringAction = nil
    }

    func recordSupport(_ isSupported: Bool, for action: AgonAction) {
        states[action.name] = isSupported ? .supported : .unsupported
    }

    func finishProbe(for displayID: String) {
        probeCache[displayID] = states
    }

    func restoreCachedProbe(for displayID: String) -> Bool {
        guard let cached = probeCache[displayID] else { return false }
        states = cached
        return true
    }

    func restoreProbeStates(_ restoredStates: [String: AgonActionState], for displayID: String) {
        states = restoredStates
        probeCache[displayID] = restoredStates
    }

    func beginTrigger(for action: AgonAction) -> Bool {
        guard triggeringAction == nil else { return false }
        triggeringAction = action.name
        return true
    }

    func finishTrigger(for action: AgonAction) {
        guard triggeringAction == action.name else { return }
        triggeringAction = nil
    }

    func cancelTrigger() {
        triggeringAction = nil
    }

    func state(for action: AgonAction) -> AgonActionState {
        states[action.name] ?? .idle
    }

    func visibleActions(from actions: [AgonAction]) -> [AgonAction] {
        actions.filter { state(for: $0) == .supported }
    }
}
