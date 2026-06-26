import SwiftUI

struct MonitorRow: View {
    let monitor: MonitorConfig
    let monitorStore: MonitorStore
    let toastState: ToastState

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: "display")
                    .font(.body)
                    .foregroundStyle(.secondary)

                Text(monitor.displayName)

                Spacer()

                if let label = monitorStore.currentInputLabel(for: monitor) {
                    Text(label)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(.white.opacity(0.06), in: Capsule())
                }
            }

            HStack(spacing: 6) {
                ForEach(monitor.inputMappings) { mapping in
                    InputChip(
                        label: mapping.label,
                        isActive: monitor.currentInputValue == mapping.ddcValue
                    ) {
                        Task {
                            do {
                                try await monitorStore.switchInput(
                                    monitorID: monitor.edidUUID,
                                    to: mapping.ddcValue
                                )
                            } catch {
                                toastState.show(
                                    "\(monitor.displayName): failed to switch to \(mapping.label)",
                                    isError: true
                                )
                            }
                        }
                    }
                }
            }
            .padding(.leading, 28)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }
}

private struct InputChip: View {
    let label: String
    let isActive: Bool
    let onTap: () -> Void

    @State private var isHovered = false

    private var chipFill: Color {
        if isActive {
            .accentColor
        } else if isHovered {
            .white.opacity(0.1)
        } else {
            .white.opacity(0.05)
        }
    }

    var body: some View {
        Button(action: onTap) {
            Text(label)
                .font(.subheadline)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(chipFill, in: RoundedRectangle(cornerRadius: 6))
                .foregroundStyle(isActive ? .white : .primary)
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
    }
}
