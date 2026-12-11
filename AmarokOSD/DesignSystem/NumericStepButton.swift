import SwiftUI

struct NumericStepButton: View {
    let title: String
    let systemName: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 13, weight: .semibold))
                .frame(width: 28, height: 28)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .liquidGlass(in: Circle(), interactive: true, fallback: AnyShapeStyle(.thinMaterial))
        .accessibilityLabel(Text(title))
    }
}

#Preview {
    ZStack {
        AmbientMeshBackground(category: .picture)
        HStack(spacing: 12) {
            NumericStepButton(title: "减小数值", systemName: "minus", action: {})
            NumericStepButton(title: "增大数值", systemName: "plus", action: {})
        }
        .padding(24)
    }
}
