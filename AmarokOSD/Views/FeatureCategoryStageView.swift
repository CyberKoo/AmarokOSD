import SwiftUI

struct FeatureCategoryStageView: View {
    let model: AppModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var displays: DisplayStore { model.displayStore }
    private var catalog: FeatureCatalogStore { model.catalogStore }
    private var featureStates: FeatureStateStore { model.featureStore }
    private var actionStates: ActionStateStore { model.actionStore }
    private var drafts: FeatureDraftStore { model.draftStore }

    private var visibleFeatures: [AgonFeature] {
        catalog.visibleFeatures(using: featureStates)
    }

    private var visibleActions: [AgonAction] {
        catalog.visibleActions(using: actionStates)
    }

    private var allVisibleFeatures: [AgonFeature] {
        featureStates.visibleFeatures(from: catalog.features)
    }

    private var allVisibleItemCount: Int {
        allVisibleFeatures.count + actionStates.visibleActions(from: catalog.actions).count
    }

    private var visibleItemCount: Int {
        visibleFeatures.count + visibleActions.count
    }

    private var actionSectionTitle: String {
        !catalog.hasSearchQuery && catalog.selectedCategory == .panelCare ? "面板操作" : "快捷操作"
    }

    private var pendingChanges: [PendingFeatureChange] {
        drafts.pendingChanges(in: catalog.features, featureStates: featureStates)
    }

    private var showsFloatingBar: Bool {
        featureStates.isProbing || !pendingChanges.isEmpty || featureStates.writingFeature != nil
    }

    private var sections: [FeatureSection] {
        FeatureSection.sections(
            for: visibleFeatures,
            category: catalog.selectedCategory,
            isSearching: catalog.hasSearchQuery
        )
    }

    var body: some View {
        Group {
            if featureStates.isProbing && allVisibleItemCount == 0 {
                WorkspaceStateContainer {
                    ProbeProgress(store: featureStates, total: catalog.features.count)
                        .frame(maxWidth: 420)
                }
                .accessibilityIdentifier("initial-probe-progress")
            } else if !featureStates.isProbing && featureStates.states.isEmpty {
                WorkspaceStateContainer {
                    FeatureLoadingState()
                }
            } else if !featureStates.isProbing && allVisibleItemCount == 0 {
                WorkspaceStateContainer {
                    ContentUnavailableView(
                        "没有支持的功能",
                        systemImage: "display",
                        description: Text("当前显示器没有可调节的设置")
                    )
                }
                .accessibilityIdentifier("no-supported-features-state")
            } else if catalog.hasSearchQuery && visibleItemCount == 0 {
                FeatureSearchEmptyState()
            } else {
                stageScrollView
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.clear)
        .overlay(alignment: .bottom) {
            floatingBottomOverlay
        }
        .animation(reduceMotion ? nil : .spring(response: 0.32, dampingFraction: 0.84), value: showsFloatingBar)
    }

    private func liveRatio(forFeatureNamed name: String) -> Double? {
        guard let feature = catalog.features.first(where: { $0.name == name }),
              case .ready(let value) = featureStates.state(for: feature),
              value.maximum > 0 else { return nil }
        let current = drafts.value(for: feature, current: value)
        return Double(current) / Double(value.maximum)
    }

    private var scrollResetKey: String {
        "\(displays.selectedID ?? "")|\(catalog.selectedCategory.rawValue)|\(catalog.hasSearchQuery)"
    }

    private var stageScrollView: some View {
        let pinnedDisplay = catalog.hasSearchQuery ? nil : displays.selectedDisplay

        return VStack(spacing: 0) {
            if let display = pinnedDisplay {
                PinnedDisplayHeader(
                    display: display,
                    supportedFeatureCount: featureStates.isProbing ? nil : allVisibleItemCount,
                    liveBrightness: liveRatio(forFeatureNamed: "brightness"),
                    liveContrast: liveRatio(forFeatureNamed: "contrast")
                )
            }

            ScrollViewReader { scrollProxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: AppTheme.sectionSpacing) {
                        stageHeader
                        stageSections
                    }
                    .frame(maxWidth: AppTheme.contentMaxWidth, alignment: .leading)
                    .padding(.horizontal, AppTheme.pagePadding)
                    .padding(.top, pinnedDisplay == nil ? 16 : 8)
                    .padding(.bottom, showsFloatingBar ? 92 : 28)
                    .frame(maxWidth: .infinity)
                    .id("stage-top")
                    .enclosingOverlayScrollIndicators()
                }
                .scrollContentBackground(.hidden)
                .automaticTopScrollEdgeEffect()
                .onChange(of: scrollResetKey) { _, _ in
                    scrollProxy.scrollTo("stage-top", anchor: .top)
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("feature-stage")
    }

    @ViewBuilder
    private var stageSections: some View {
        if visibleItemCount == 0 {
            ContentUnavailableView(
                "此分类下没有可调节的设置",
                systemImage: catalog.selectedCategory.iconName,
                description: Text("可选择其他分类，或重新检测当前显示器")
            )
            .frame(maxWidth: .infinity, minHeight: 240)
            .accessibilityIdentifier("category-empty-state")
        } else {
            ForEach(sections) { section in
                SettingsCard(title: section.title) {
                    ForEach(Array(section.features.enumerated()), id: \.element.id) { index, feature in
                        if index > 0 {
                            Divider()
                                .opacity(0.45)
                                .padding(.leading, 46)
                        }
                        featureRow(for: feature)
                    }
                }
            }

            if !visibleActions.isEmpty {
                ActionSectionCard(
                    title: actionSectionTitle,
                    actions: visibleActions,
                    triggeringAction: actionStates.triggeringAction,
                    isDisabled: model.isMutationInFlight,
                    onTrigger: model.triggerAction
                )
            }
        }
    }

    private var stageHeader: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                Text(catalog.hasSearchQuery ? "搜索结果" : catalog.selectedCategory.title)
                    .font(.title2.weight(.semibold))
                Spacer()
                Text("\(visibleItemCount) 项")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            Text(
                catalog.hasSearchQuery
                    ? "与“\(catalog.searchText.trimmingCharacters(in: .whitespacesAndNewlines))”匹配的设置"
                    : catalog.selectedCategory.subtitle
            )
            .font(.callout)
            .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 4)
    }

    private func featureRow(for feature: AgonFeature) -> some View {
        let state = featureStates.state(for: feature)
        let isDirty: Bool = if case .ready(let value) = state {
            drafts.isDirty(feature, current: value)
        } else {
            false
        }
        let draftValue: UInt16? = if case .ready(let value) = state {
            drafts.value(for: feature, current: value)
        } else {
            nil
        }

        return FeatureControlRow(
            feature: feature,
            state: state,
            draftValue: draftValue,
            isDirty: isDirty,
            isReading: featureStates.readingFeature == feature.name,
            isWriting: featureStates.writingFeature == feature.name,
            isAnyWriteInFlight: model.isMutationInFlight,
            onDraftChange: { model.setDraft($0, for: feature) },
            onRead: { model.read(feature) },
            onReset: { model.resetDraft(for: feature) }
        )
    }

    @ViewBuilder
    private var floatingBottomOverlay: some View {
        if featureStates.isProbing && allVisibleItemCount > 0 {
            FloatingGlassBar {
                HStack(spacing: 12) {
                    ProbeProgress(store: featureStates, total: catalog.features.count)
                        .frame(width: 240)
                    Button("取消", action: model.cancelProbe)
                        .liquidGlassButtonStyle()
                        .controlSize(.small)
                }
            }
            .padding(.bottom, 20)
            .transition(.move(edge: .bottom).combined(with: .opacity))
        } else if !pendingChanges.isEmpty || featureStates.writingFeature != nil {
            PendingChangesBar(
                pendingChanges: pendingChanges,
                isWriting: featureStates.writingFeature != nil,
                onReset: model.resetAllDrafts,
                onApply: model.applyPendingDrafts
            )
            .padding(.bottom, 20)
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }
}

private struct PinnedDisplayHeader: View {
    let display: AgonDisplay
    let supportedFeatureCount: Int?
    let liveBrightness: Double?
    let liveContrast: Double?

    var body: some View {
        DisplayHeaderCard(
            display: display,
            supportedFeatureCount: supportedFeatureCount,
            liveBrightness: liveBrightness,
            liveContrast: liveContrast
        )
        .frame(maxWidth: AppTheme.contentMaxWidth, alignment: .leading)
        .padding(.horizontal, AppTheme.pagePadding)
        .padding(.top, 16)
        .padding(.bottom, 10)
        .frame(maxWidth: .infinity)
        .zIndex(1)
    }
}

#if DEBUG
#Preview {
    FeatureCategoryStageView(model: AppFactory.makeSimulated())
        .frame(width: 820, height: 700)
}
#endif
