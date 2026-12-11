import SwiftUI

struct AlertPresenter: View {
    let store: AlertStore

    private var isPresented: Binding<Bool> {
        Binding(
            get: { store.alert != nil },
            set: { if !$0 { store.alert = nil } }
        )
    }

    var body: some View {
        Color.clear
            .frame(width: 0, height: 0)
            .alert(
                store.alert?.title ?? "",
                isPresented: isPresented,
                presenting: store.alert
            ) { _ in
                Button("好", role: .cancel) {}
            } message: { alert in
                Text(alert.message)
            }
    }
}
