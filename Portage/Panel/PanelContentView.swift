import SwiftUI

struct PanelContentView: View {
    let monitorStore: MonitorStore
    let presetStore: PresetStore
    let toastState: ToastState
    let onDismiss: () -> Void

    @FocusState private var focusedSection: PanelSection?

    enum PanelSection: Hashable {
        case preset(UUID)
        case monitor(String)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !presetStore.presets.isEmpty {
                SectionHeader(title: "Presets")
                ForEach(presetStore.presets) { preset in
                    PresetRow(preset: preset) {
                        Task { await presetStore.activate(preset: preset) }
                        onDismiss()
                    }
                    .focused($focusedSection, equals: .preset(preset.id))
                }

                Divider()
                    .padding(.vertical, 4)
            }

            SectionHeader(title: "Monitors")
            ForEach(monitorStore.monitors) { monitor in
                MonitorRow(monitor: monitor, monitorStore: monitorStore)
                    .focused($focusedSection, equals: .monitor(monitor.edidUUID))
            }
        }
        .padding(12)
        .frame(width: 380)
        .onKeyPress(.escape) {
            onDismiss()
            return .handled
        }
        .overlay(alignment: .bottom) {
            if let toast = toastState.currentToast {
                ToastView(message: toast) { toastState.dismiss() }
                    .padding(.bottom, 8)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }
}

private struct SectionHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.caption)
            .foregroundStyle(.secondary)
            .textCase(.uppercase)
            .padding(.horizontal, 8)
            .padding(.bottom, 4)
    }
}
