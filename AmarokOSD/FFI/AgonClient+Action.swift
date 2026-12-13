import Foundation

extension AgonClient {
    func isActionSupported(displayID: String, action: String) async throws -> Bool {
        try await perform {
            var supported: UInt8 = 0
            var error: OpaquePointer?
            let status = displayID.withCString { displayID in
                action.withCString { action in
                    agon_action_supported(self.session.pointer, displayID, action, &supported, &error)
                }
            }
            try AgonFFI.check(status, error: error)
            return supported != 0
        }
    }

    func triggerAction(displayID: String, action: String) async throws {
        try await perform {
            var error: OpaquePointer?
            let status = displayID.withCString { displayID in
                action.withCString { action in
                    agon_action_trigger(self.session.pointer, displayID, action, &error)
                }
            }
            try AgonFFI.check(status, error: error)
        }
    }
}
