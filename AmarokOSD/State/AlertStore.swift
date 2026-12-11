import Observation

@MainActor
@Observable
final class AlertStore {
    var alert: AgonAlert?
}
