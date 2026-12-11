import SwiftUI

struct AppBackground: View {
    let showsAccents: Bool
    var category: FeatureCategory?

    init(showsAccents: Bool = false, category: FeatureCategory? = nil) {
        self.showsAccents = showsAccents
        self.category = category
    }

    var body: some View {
        if showsAccents {
            AmbientMeshBackground(category: category)
        } else {
            AppTheme.pageBackground
                .ignoresSafeArea()
        }
    }
}

#Preview {
    AppBackground(showsAccents: true, category: .picture)
        .frame(width: 600, height: 400)
}
