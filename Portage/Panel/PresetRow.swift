import SwiftUI

struct PresetRow: View {
    let preset: Preset
    let onActivate: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: onActivate) {
            HStack {
                Image(systemName: "rectangle.stack")
                    .foregroundStyle(.secondary)
                Text(preset.name)
                    .font(.system(.body, design: .rounded))
                Spacer()
                Text("\(preset.assignments.count) monitor\(preset.assignments.count == 1 ? "" : "s")")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(isHovered ? Color.accentColor.opacity(0.1) : .clear, in: RoundedRectangle(cornerRadius: 6))
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
    }
}
