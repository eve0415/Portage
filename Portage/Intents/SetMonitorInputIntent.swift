import AppIntents

struct SetMonitorInputIntent: AppIntent {
    static var title: LocalizedStringResource = "Set Monitor Input"
    static var description: IntentDescription = "Switch a specific monitor to a given input source"

    @Parameter(title: "Monitor")
    var monitor: MonitorEntity

    @Parameter(title: "Input")
    var inputLabel: String

    @MainActor
    func perform() async throws -> some IntentResult {
        let env = AppEnvironment.shared
        guard let config = env.monitorStore.monitors.first(where: { $0.edidUUID == monitor.id }) else {
            throw SetMonitorInputError.monitorNotFound
        }
        guard let mapping = config.inputMappings.first(where: { $0.label == inputLabel }) else {
            let available = config.inputMappings.map(\.label).joined(separator: ", ")
            throw SetMonitorInputError.inputNotFound(available)
        }
        try await env.monitorStore.switchInput(monitorID: config.edidUUID, to: mapping.ddcValue)
        return .result()
    }
}

enum SetMonitorInputError: Error, CustomLocalizedStringResourceConvertible {
    case monitorNotFound
    case inputNotFound(String)

    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .monitorNotFound:
            "Monitor not found"
        case .inputNotFound(let available):
            "Input not found. Available: \(available)"
        }
    }
}
