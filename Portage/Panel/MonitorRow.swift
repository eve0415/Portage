import SwiftUI

struct MonitorRow: View {
    let monitor: MonitorConfig
    let monitorStore: MonitorStore

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: "display")
                    .foregroundStyle(.secondary)
                Text(monitor.displayName)
                    .font(.system(.body, design: .rounded))
                Spacer()
                if let label = monitorStore.currentInputLabel(for: monitor) {
                    Text(label)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.quaternary, in: Capsule())
                }
            }

            HStack(spacing: 4) {
                ForEach(monitor.inputMappings) { mapping in
                    InputChip(
                        label: mapping.label,
                        isActive: monitor.currentInputValue == mapping.ddcValue
                    ) {
                        Task {
                            try? await monitorStore.switchInput(
                                monitorID: monitor.edidUUID,
                                to: mapping.ddcValue
                            )
                        }
                    }
                }
            }
            .padding(.leading, 24)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
    }
}

private struct InputChip: View {
    let label: String
    let isActive: Bool
    let onTap: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: onTap) {
            Text(label)
                .font(.caption)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(
                    isActive ? Color.accentColor.opacity(0.2) : (isHovered ? Color.secondary.opacity(0.1) : .clear),
                    in: RoundedRectangle(cornerRadius: 4)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .strokeBorder(isActive ? Color.accentColor : .clear, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
    }
}
