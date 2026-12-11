import SwiftUI

struct IconBadge: View {
    let systemName: String
    var size: Double = 56
    var showsBackground = false
    var tint: Color = .accentColor

    var body: some View {
        Image(systemName: systemName)
            .font(size > 48 ? .largeTitle : .title3.weight(.medium))
            .foregroundStyle(showsBackground ? tint : Color.primary)
            .frame(width: size, height: size)
            .background {
                if showsBackground {
                    RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                        .fill(tint.opacity(0.14))
                }
            }
            .accessibilityHidden(true)
    }
}

#Preview {
    HStack(spacing: 16) {
        IconBadge(systemName: "display", size: 64, showsBackground: true)
        IconBadge(systemName: "sun.max.fill", size: 36, showsBackground: true)
    }
    .padding()
}
