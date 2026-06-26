import SwiftUI

struct PresetSettingsView: View {
    let presetStore: PresetStore
    let monitorStore: MonitorStore
    @State private var selectedPresetID: UUID?
    @State private var localPresets: [Preset] = []

    var body: some View {
        HStack(spacing: 0) {
            VStack(spacing: 0) {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(localPresets) { preset in
                            PresetSidebarRow(
                                preset: preset,
                                isSelected: selectedPresetID == preset.id
                            ) {
                                selectedPresetID = preset.id
                            }
                        }
                    }
                }

                Divider()

                HStack(spacing: 4) {
                    Button {
                        let preset = Preset(name: "New Preset")
                        localPresets.append(preset)
                        presetStore.addPreset(preset)
                        selectedPresetID = preset.id
                    } label: {
                        Image(systemName: "plus")
                    }
                    Button {
                        if let id = selectedPresetID {
                            localPresets.removeAll { $0.id == id }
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
            .frame(width: 200)

            Divider()

            Group {
                if let id = selectedPresetID,
                   let preset = localPresets.first(where: { $0.id == id })
                {
                    PresetDetailView(
                        preset: preset,
                        presetStore: presetStore,
                        monitorStore: monitorStore,
                        onUpdate: { updated in
                            if let idx = localPresets.firstIndex(where: { $0.id == updated.id }) {
                                localPresets[idx] = updated
                            }
                        }
                    )
                } else {
                    ContentUnavailableView("Select a Preset", systemImage: "rectangle.stack")
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onAppear {
            localPresets = presetStore.presets
        }
    }
}

private struct PresetDetailView: View {
    let preset: Preset
    let presetStore: PresetStore
    let monitorStore: MonitorStore
    let onUpdate: (Preset) -> Void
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
                        onUpdate(updated)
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
                                        onUpdate(updated)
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

private struct PresetSidebarRow: View {
    let preset: Preset
    let isSelected: Bool
    let onSelect: () -> Void

    @State private var isHovered = false

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(preset.name)
            Text(
                "\(preset.assignments.count) monitor\(preset.assignments.count == 1 ? "" : "s")"
            )
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 4)
                .fill(isSelected ? Color.accentColor : isHovered ? .white.opacity(0.05) : .clear)
                .padding(.horizontal, 4)
        )
        .foregroundStyle(isSelected ? .white : .primary)
        .contentShape(Rectangle())
        .onTapGesture(perform: onSelect)
        .onHover { isHovered = $0 }
    }
}
