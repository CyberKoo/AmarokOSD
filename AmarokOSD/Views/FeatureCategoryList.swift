import SwiftUI

struct FeatureCategoryList: View {
    let categories: [FeatureCategory]
    let selection: Binding<FeatureCategory>

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("功能分类")
                .font(.headline)
                .padding(.horizontal, 20)

            List(selection: selection) {
                ForEach(categories) { category in
                    Label(category.title, systemImage: category.iconName)
                        .lineLimit(2)
                        .tag(category)
                        .accessibilityIdentifier("category-\(category.rawValue)")
                }
            }
            .listStyle(.sidebar)
            .accessibilityIdentifier("workspace-category-list")
        }
    }
}

#Preview {
    FeatureCategoryList(
        categories: FeatureCategory.allCases,
        selection: .constant(.picture)
    )
    .frame(width: 240, height: 500)
}
