import KeyboardShortcuts
import SwiftUI

struct HotkeySettingsView: View {
    let presetStore: PresetStore

    var body: some View {
        Form {
            Section("Panel") {
                HStack {
                    Text("Toggle Panel")
                    Spacer()
                    KeyboardShortcuts.Recorder(for: .togglePanel)
                }
            }

            Section("Presets") {
                if presetStore.presets.isEmpty {
                    Text("No presets configured")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(presetStore.presets) { preset in
                        if let hotkeyName = preset.hotkeyName {
                            HStack {
                                Text(preset.name)
                                Spacer()
                                KeyboardShortcuts.Recorder(for: KeyboardShortcuts.Name(hotkeyName))
                            }
                        } else {
                            HStack {
                                Text(preset.name)
                                Spacer()
                                Button("Assign Hotkey") {
                                    var updated = preset
                                    updated.hotkeyName = "preset-\(preset.id.uuidString)"
                                    presetStore.updatePreset(updated)
                                }
                            }
                        }
                    }
                }
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}
