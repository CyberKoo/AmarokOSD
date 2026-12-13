import SwiftUI

struct ActionSectionCard: View {
    let title: String
    let actions: [AgonAction]
    let triggeringAction: String?
    let isDisabled: Bool
    let onTrigger: (AgonAction, Bool) -> Void

    var body: some View {
        SettingsCard(title: title) {
            ForEach(Array(actions.enumerated()), id: \.element.id) { index, action in
                if index > 0 {
                    Divider()
                        .opacity(0.45)
                        .padding(.leading, 46)
                }
                ActionControlRow(
                    action: action,
                    isTriggering: triggeringAction == action.name,
                    isDisabled: isDisabled,
                    onTrigger: { confirmed in
                        onTrigger(action, confirmed)
                    }
                )
            }
        }
    }
}

#if DEBUG
#Preview {
    ActionSectionCard(
        title: "面板操作",
        actions: SimulatedValueFactory.makeActions(),
        triggeringAction: nil,
        isDisabled: false,
        onTrigger: { _, _ in }
    )
    .frame(width: 580)
    .padding()
    .background(AppTheme.pageBackground)
}
#endif
