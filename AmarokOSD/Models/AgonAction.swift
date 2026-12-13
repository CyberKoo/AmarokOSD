import Foundation

struct AgonAction: Identifiable, Hashable, Sendable {
    let name: String
    let address: String
    let value: UInt16

    var id: String { name }
}
