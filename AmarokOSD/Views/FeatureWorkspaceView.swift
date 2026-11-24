import SwiftUI

struct FeatureWorkspaceView: View {
    let model: AppModel
    @ObservedObject var catalog: FeatureCatalogStore
    @ObservedObject var featureStates: FeatureStateStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(model: AppModel) {
        self.model = model
        catalog = model.catalogStore
        featureStates = model.featureStore
    }

    private var visibleFeatures: [AgonFeature] {
        catalog.visibleFeatures(using: featureStates)
    }

    private var hasAnyVisibleFeatures: Bool {
        !featureStates.visibleFeatures(from: catalog.features).isEmpty
    }

    private var showsInitialProbe: Bool {
        featureStates.isProbing && visibleFeatures.isEmpty
    }

    private var showsProbeOverlay: Bool {
        featureStates.isProbing && !visibleFeatures.isEmpty
    }

    private var title: String {
        catalog.hasSearchQuery ? "搜索结果" : catalog.selectedCategory.title
    }

    private var subtitle: String {
        catalog.hasSearchQuery ? "找到 \(visibleFeatures.count) 项功能" : catalog.selectedCategory.subtitle
    }

    private var listSelection: Binding<String?> {
        Binding(
            get: { catalog.selectedName },
            set: { name in
                Task { @MainActor in model.selectFeature(name) }
            }
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            if showsInitialProbe {
                WorkspaceStateContainer {
                    ProbeProgress(store: featureStates, total: catalog.features.count)
                        .frame(maxWidth: 420)
                }
                .accessibilityIdentifier("initial-probe-progress")
            } else {
                header

                if featureStates.states.isEmpty {
                    FeatureLoadingState()
                        .padding(AppTheme.pagePadding)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if visibleFeatures.isEmpty {
                    emptyState
                } else {
                    featureList
                }
            }
        }
        .overlay(alignment: .bottom) {
            if showsProbeOverlay {
                ProbeProgress(store: featureStates, total: catalog.features.count)
                    .liquidGlass(cornerRadius: 16)
                    .frame(maxWidth: 420)
                    .padding(24)
                    .transition(.opacity)
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.16), value: showsProbeOverlay)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text(title)
                    .font(.title2.bold())
                Spacer()
                Text("\(visibleFeatures.count)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            Text(subtitle)
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 18)
        .padding(.top, 18)
        .padding(.bottom, 15)
    }

    private var featureList: some View {
        List(selection: listSelection) {
            ForEach(visibleFeatures) { feature in
                FeatureListRow(feature: feature, store: featureStates)
                    .tag(feature.name as String?)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 2, leading: 8, bottom: 2, trailing: 8))
                    .listRowBackground(Color.clear)
            }
        }
        .listStyle(.inset)
        .scrollContentBackground(.hidden)
        .accessibilityIdentifier("feature-list")
    }

    @ViewBuilder
    private var emptyState: some View {
        if catalog.hasSearchQuery {
            FeatureSearchEmptyState()
        } else if !hasAnyVisibleFeatures {
            WorkspaceStateContainer {
                ContentUnavailableView(
                    "没有支持的功能",
                    systemImage: "display",
                    description: Text("当前显示器没有可调整的功能")
                )
            }
            .accessibilityIdentifier("no-supported-features-state")
        } else {
            WorkspaceStateContainer {
                ContentUnavailableView(
                    "此分类没有可调整的功能",
                    systemImage: catalog.selectedCategory.iconName,
                    description: Text("可选择其他分类，或重新探测当前显示器")
                )
            }
            .accessibilityIdentifier("category-empty-state")
        }
    }
}

#if DEBUG
#Preview {
    FeatureWorkspaceView(model: AppFactory.makeSimulated())
        .frame(width: 340, height: 700)
}
#endif
