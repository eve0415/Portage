import SwiftUI

struct MonitorSettingsView: View {
    @Bindable var monitorStore: MonitorStore
    @State private var selectedMonitorID: String?

    var body: some View {
        HStack(spacing: 0) {
            List(selection: $selectedMonitorID) {
                ForEach(monitorStore.monitors) { monitor in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(monitor.displayName)
                        Text(monitor.manufacturer)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 2)
                    .tag(monitor.edidUUID)
                }
            }
            .listStyle(.sidebar)
            .frame(width: 200)

            Divider()

            Group {
                if let id = selectedMonitorID,
                   let monitor = monitorStore.monitors.first(where: { $0.edidUUID == id })
                {
                    MonitorDetailView(monitor: monitor, monitorStore: monitorStore)
                } else {
                    ContentUnavailableView("Select a Monitor", systemImage: "display")
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

private struct MonitorDetailView: View {
    let monitor: MonitorConfig
    @Bindable var monitorStore: MonitorStore
    @State private var editedName: String = ""

    var body: some View {
        Form {
            Section("Display Info") {
                TextField("Name", text: $editedName)
                    .onAppear { editedName = monitor.displayName }
                    .onChange(of: monitor.id) { editedName = monitor.displayName }
                    .onSubmit {
                        monitorStore.updateDisplayName(
                            monitorID: monitor.edidUUID,
                            name: editedName
                        )
                    }
                LabeledContent("Manufacturer", value: monitor.manufacturer)
                LabeledContent("Serial", value: monitor.alphanumericSerial)
                if let current = monitor.currentInputValue {
                    let label = monitorStore.currentInputLabel(for: monitor) ?? "Unknown"
                    LabeledContent("Current Input", value: "\(label) (DDC \(current))")
                }
            }

            Section("Input Mappings") {
                ForEach(monitor.inputMappings) { mapping in
                    LabeledContent(mapping.label) {
                        Text("DDC \(mapping.ddcValue)")
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .formStyle(.grouped)
    }
}
