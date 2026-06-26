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
                    .padding(.top, 4)

                ForEach(presetStore.presets) { preset in
                    PresetRow(preset: preset) {
                        Task { await presetStore.activate(preset: preset) }
                        onDismiss()
                    }
                    .focused($focusedSection, equals: .preset(preset.id))
                }

                Divider()
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
            }

            SectionHeader(title: "Monitors")
                .padding(.top, presetStore.presets.isEmpty ? 4 : 0)

            ForEach(monitorStore.monitors) { monitor in
                MonitorRow(monitor: monitor, monitorStore: monitorStore, toastState: toastState)
                    .focused($focusedSection, equals: .monitor(monitor.edidUUID))
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .frame(width: 380)
        .onKeyPress(.escape) {
            onDismiss()
            return .handled
        }
        .overlay(alignment: .bottom) {
            if let toast = toastState.currentToast {
                ToastView(message: toast) { toastState.dismiss() }
                    .padding(.bottom, 12)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .animation(.snappy(duration: 0.25), value: toastState.currentToast?.id)
            }
        }
    }
}

private struct SectionHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.subheadline.weight(.medium))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 12)
            .padding(.bottom, 4)
    }
}
