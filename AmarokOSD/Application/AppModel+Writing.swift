import Foundation

extension AppModel {
    func setDraft(_ value: UInt16, for feature: AgonFeature) {
        guard case .ready(let current) = featureStore.state(for: feature) else { return }
        draftStore.setDraft(value, for: feature, current: current)
    }

    func resetDraft(for feature: AgonFeature) {
        draftStore.clearDraft(for: feature.name)
    }

    func resetAllDrafts() {
        draftStore.clearAll()
    }

    func applyPendingDrafts(confirmed: Bool) {
        guard let client,
              let displayID = displayStore.selectedID,
              !isMutationInFlight else { return }

        let pending = draftStore.pendingChanges(
            in: catalogStore.features,
            featureStates: featureStore
        )
        guard !pending.isEmpty else { return }

        if pending.contains(where: { $0.feature.requiresWriteConfirmation }) && !confirmed {
            alertStore.alert = AgonAlert(
                title: "确认更改",
                message: "待应用的更改包含可能中断画面或启动面板维护的设置。"
            )
            return
        }

        cancelRead()
        cancelValueSync()
        cancelProbe()

        writeTask = Task {
            for change in pending {
                guard !Task.isCancelled, displayStore.selectedID == displayID else { return }
                guard featureStore.beginWrite(for: change.feature) else { return }
                do {
                    let readback = try await client.set(
                        displayID: displayID,
                        feature: change.feature.name,
                        value: change.value
                    )
                    guard !Task.isCancelled, displayStore.selectedID == displayID else { return }
                    featureStore.finishWrite(readback, for: change.feature, displayID: displayID)
                    persistFeatureValue(readback, for: change.feature)
                    draftStore.clearDraft(for: change.feature.name)
                } catch {
                    guard !Task.isCancelled, displayStore.selectedID == displayID else { return }
                    featureStore.failWrite(for: change.feature)
                    show(error)
                    return
                }
            }
        }
    }

    func set(_ value: UInt16, for feature: AgonFeature, confirmed: Bool) {
        guard let client,
              let displayID = displayStore.selectedID,
              !isMutationInFlight else { return }
        guard !feature.requiresWriteConfirmation || confirmed else {
            alertStore.alert = AgonAlert(
                title: "确认更改",
                message: "修改此项可能中断画面或启动面板维护。"
            )
            return
        }
        if case .ready(let current)? = featureStore.states[feature.name], !feature.canWrite(value, for: current) {
            if let maximum = feature.numericMaximum(for: current), value > maximum {
                alertStore.alert = AgonAlert(title: "数值超出范围", message: "最大值为 \(maximum)。")
            } else {
                alertStore.alert = AgonAlert(title: "数值无效", message: "该数值不在当前显示器支持的选项范围内。")
            }
            return
        }

        guard featureStore.beginWrite(for: feature) else { return }
        cancelRead()
        cancelValueSync()
        cancelProbe()
        writeTask = Task {
            do {
                let readback = try await client.set(displayID: displayID, feature: feature.name, value: value)
                guard !Task.isCancelled, displayStore.selectedID == displayID else { return }
                featureStore.finishWrite(readback, for: feature, displayID: displayID)
                persistFeatureValue(readback, for: feature)
                draftStore.clearDraft(for: feature.name)
            } catch {
                guard !Task.isCancelled, displayStore.selectedID == displayID else { return }
                featureStore.failWrite(for: feature)
                show(error)
            }
        }
    }
}
