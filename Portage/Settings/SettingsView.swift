import SwiftUI

struct SettingsView: View {
    let monitorStore: MonitorStore
    let presetStore: PresetStore

    var body: some View {
        TabView {
            Tab("General", systemImage: "gear") {
                GeneralSettingsView()
            }
            Tab("Monitors", systemImage: "display") {
                MonitorSettingsView(monitorStore: monitorStore)
            }
            Tab("Presets", systemImage: "rectangle.stack") {
                PresetSettingsView(presetStore: presetStore, monitorStore: monitorStore)
            }
            Tab("Hotkeys", systemImage: "keyboard") {
                HotkeySettingsView(presetStore: presetStore)
            }
        }
        .frame(width: 550, height: 400)
    }
}
