import SwiftUI

struct MonitorSettingsView: View {
    @Bindable var monitorStore: MonitorStore
    @State private var selectedMonitorID: String?

    var body: some View {
        HSplitView {
            List(monitorStore.monitors, selection: $selectedMonitorID) { monitor in
                VStack(alignment: .leading) {
                    Text(monitor.displayName)
                        .font(.headline)
                    Text(monitor.manufacturer)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .tag(monitor.edidUUID)
            }
            .frame(minWidth: 180)

            if let id = selectedMonitorID,
               let monitor = monitorStore.monitors.first(where: { $0.edidUUID == id })
            {
                MonitorDetailView(monitor: monitor, monitorStore: monitorStore)
            } else {
                ContentUnavailableView("Select a Monitor", systemImage: "display")
            }
        }
        .padding()
    }
}

private struct MonitorDetailView: View {
    let monitor: MonitorConfig
    @Bindable var monitorStore: MonitorStore
    @State private var editedName: String = ""

    var body: some View {
        Form {
            Section("Display") {
                TextField("Name", text: $editedName)
                    .onAppear { editedName = monitor.displayName }
                    .onSubmit { monitorStore.updateDisplayName(monitorID: monitor.edidUUID, name: editedName) }
                LabeledContent("Manufacturer", value: monitor.manufacturer)
                LabeledContent("Serial", value: monitor.alphanumericSerial)
                if let current = monitor.currentInputValue {
                    let label = monitorStore.currentInputLabel(for: monitor) ?? "Unknown"
                    LabeledContent("Current Input", value: "\(label) (\(current))")
                }
            }

            Section("Input Mappings") {
                ForEach(monitor.inputMappings) { mapping in
                    HStack {
                        Text(mapping.label)
                        Spacer()
                        Text("DDC: \(mapping.ddcValue)")
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .formStyle(.grouped)
    }
}
