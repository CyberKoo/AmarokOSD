import SwiftUI

struct DisplayInfoButton: View {
    let display: AgonDisplay
    @State private var showInfo = false

    var body: some View {
        Button("显示器信息", systemImage: "info.circle") {
            showInfo = true
        }
        .labelStyle(.iconOnly)
        .buttonStyle(.borderless)
        .accessibilityLabel(Text("显示器信息"))
        .accessibilityIdentifier("display-info")
        .popover(isPresented: $showInfo, arrowEdge: .bottom) {
            VStack(alignment: .leading, spacing: 10) {
                Text(display.name)
                    .font(.headline)
                DisplayDetailLine(label: "厂商", value: display.vendorLabel)
                DisplayDetailLine(label: "型号", value: display.modelLabel)
                DisplayDetailLine(label: "序列号", value: "\(display.serialNumber)")
                DisplayDetailLine(label: "位置", value: display.location)
            }
            .padding(18)
            .frame(width: 300, alignment: .leading)
        }
    }
}

#if DEBUG
#Preview {
    DisplayInfoButton(
        display: AgonDisplay(
            id: "1",
            name: "Simulated Display",
            location: "IOService:/simulation/display-1",
            vendorID: 0x1234,
            modelID: 0x5678,
            serialNumber: 42
        )
    )
    .padding()
}
#endif
