import SwiftUI

struct PresetSettingsView: View {
    @Bindable var presetStore: PresetStore
    let monitorStore: MonitorStore
    @State private var selectedPresetID: UUID?

    var body: some View {
        HStack(spacing: 0) {
            List(selection: $selectedPresetID) {
                ForEach(presetStore.presets) { preset in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(preset.name)
                        Text(
                            "\(preset.assignments.count) monitor\(preset.assignments.count == 1 ? "" : "s")"
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 2)
                    .tag(preset.id)
                }
            }
            .listStyle(.sidebar)
            .frame(width: 200)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                HStack(spacing: 4) {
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
                .buttonStyle(.borderless)
                .padding(8)
                .background(.bar)
            }

            Divider()

            Group {
                if let id = selectedPresetID,
                   let preset = presetStore.presets.first(where: { $0.id == id })
                {
                    PresetDetailView(
                        preset: preset,
                        presetStore: presetStore,
                        monitorStore: monitorStore
                    )
                } else {
                    ContentUnavailableView("Select a Preset", systemImage: "rectangle.stack")
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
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
                    .onChange(of: preset.id) { editedName = preset.name }
                    .onSubmit {
                        var updated = preset
                        updated.name = editedName
                        presetStore.updatePreset(updated)
                    }
            }

            Section("Monitor Assignments") {
                if monitorStore.monitors.isEmpty {
                    Text("No monitors detected")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(monitorStore.monitors) { monitor in
                        let currentAssignment = preset.assignments.first(where: {
                            $0.monitorEdidUUID == monitor.edidUUID
                        })
                        LabeledContent(monitor.displayName) {
                            Picker(
                                "",
                                selection: Binding(
                                    get: { currentAssignment?.targetInputValue ?? 0 },
                                    set: { newValue in
                                        var updated = preset
                                        updated.assignments.removeAll {
                                            $0.monitorEdidUUID == monitor.edidUUID
                                        }
                                        if newValue != 0,
                                           let mapping = monitor.inputMappings.first(where: {
                                               $0.ddcValue == newValue
                                           })
                                        {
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
                                )
                            ) {
                                Text("None").tag(UInt16(0))
                                ForEach(monitor.inputMappings) { mapping in
                                    Text(mapping.label).tag(mapping.ddcValue)
                                }
                            }
                            .fixedSize()
                        }
                    }
                }
            }
        }
        .formStyle(.grouped)
    }
}
