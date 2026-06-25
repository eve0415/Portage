import SwiftUI

struct PresetSettingsView: View {
    @Bindable var presetStore: PresetStore
    let monitorStore: MonitorStore
    @State private var selectedPresetID: UUID?

    var body: some View {
        HSplitView {
            VStack {
                List(presetStore.presets, selection: $selectedPresetID) { preset in
                    Text(preset.name)
                        .tag(preset.id)
                }
                .frame(minWidth: 180)

                HStack {
                    Button {
                        let preset = Preset(name: "New Preset")
                        presetStore.addPreset(preset)
                        selectedPresetID = preset.id
                    } label: {
                        Image(systemName: "plus")
                    }
                    Button {
                        if let id = selectedPresetID {
                            presetStore.deletePreset(id: id)
                            selectedPresetID = nil
                        }
                    } label: {
                        Image(systemName: "minus")
                    }
                    .disabled(selectedPresetID == nil)
                    Spacer()
                }
                .padding(.horizontal, 8)
                .padding(.bottom, 4)
            }

            if let id = selectedPresetID,
               let preset = presetStore.presets.first(where: { $0.id == id })
            {
                PresetDetailView(preset: preset, presetStore: presetStore, monitorStore: monitorStore)
            } else {
                ContentUnavailableView("Select a Preset", systemImage: "rectangle.stack")
            }
        }
        .padding()
    }
}

private struct PresetDetailView: View {
    let preset: Preset
    @Bindable var presetStore: PresetStore
    let monitorStore: MonitorStore
    @State private var editedName: String = ""

    var body: some View {
        Form {
            Section("Preset") {
                TextField("Name", text: $editedName)
                    .onAppear { editedName = preset.name }
                    .onSubmit {
                        var updated = preset
                        updated.name = editedName
                        presetStore.updatePreset(updated)
                    }
            }

            Section("Monitor Assignments") {
                ForEach(monitorStore.monitors) { monitor in
                    let currentAssignment = preset.assignments.first(where: {
                        $0.monitorEdidUUID == monitor.edidUUID
                    })
                    HStack {
                        Text(monitor.displayName)
                        Spacer()
                        Picker("", selection: Binding(
                            get: { currentAssignment?.targetInputValue ?? 0 },
                            set: { newValue in
                                var updated = preset
                                updated.assignments.removeAll { $0.monitorEdidUUID == monitor.edidUUID }
                                if newValue != 0, let mapping = monitor.inputMappings.first(where: { $0.ddcValue == newValue }) {
                                    updated.assignments.append(
                                        PresetAssignment(
                                            monitorEdidUUID: monitor.edidUUID,
                                            targetInputValue: newValue,
                                            targetInputLabel: mapping.label
                                        )
                                    )
                                }
                                presetStore.updatePreset(updated)
                            }
                        )) {
                            Text("None").tag(UInt16(0))
                            ForEach(monitor.inputMappings) { mapping in
                                Text(mapping.label).tag(mapping.ddcValue)
                            }
                        }
                        .frame(width: 150)
                    }
                }
            }
        }
        .formStyle(.grouped)
    }
}
