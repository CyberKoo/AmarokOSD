import Observation

@MainActor
@Observable
final class DisplayStore {
    var displays: [AgonDisplay] = []
    var selectedID: String?
    var isRefreshing = false
    var hasRefreshed = false

    var selectedDisplay: AgonDisplay? {
        displays.first { $0.id == selectedID }
    }
}
