import SwiftUI

extension View {
    @ViewBuilder
    func windowToolbarBackground<Background: ShapeStyle>(_ background: Background) -> some View {
        if #available(macOS 26.0, *) {
            self
        } else if #available(macOS 15.0, *) {
            self
                .toolbarBackground(background, for: .windowToolbar)
                .toolbarBackgroundVisibility(.visible, for: .windowToolbar)
        } else {
            self
                .toolbarBackground(background, for: .windowToolbar)
        }
    }
}
