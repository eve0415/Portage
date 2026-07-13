import SwiftUI

struct MenuBarView: View {
    @Environment(\.openSettings) private var openSettings
    let monitorStore: MonitorStore
    let presetStore: PresetStore

    var body: some View {
        Section("Presets") {
            ForEach(presetStore.presets) { preset in
                Button(preset.name) {
                    Task { await presetStore.activate(preset: preset) }
                }
            }
            if presetStore.presets.isEmpty {
                Text("No presets configured")
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear {
            Task { await monitorStore.discover() }
        }

        Divider()

        Section("Monitors") {
            ForEach(monitorStore.monitors) { monitor in
                Menu(monitor.displayName) {
                    ForEach(monitor.inputMappings) { mapping in
                        Button {
                            Task {
                                try? await monitorStore.switchInput(
                                    monitorID: monitor.edidUUID,
                                    to: mapping.ddcValue
                                )
                            }
                        } label: {
                            HStack {
                                Text(mapping.label)
                                if monitor.currentInputValue == mapping.ddcValue {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                }
            }
        }

        Divider()

        Button("Refresh Monitors") {
            Task { await monitorStore.discover() }
        }

        Button("Settings...") {
            NSApplication.shared.activate(ignoringOtherApps: true)
            openSettings()
        }
        .keyboardShortcut(",", modifiers: .command)

        Button("Quit Portage") {
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q")
    }
}
