import AppIntents

struct ActivatePresetIntent: AppIntent {
    static var title: LocalizedStringResource = "Activate Preset"
    static var description: IntentDescription = "Switch monitors to a saved preset configuration"

    @Parameter(title: "Preset")
    var preset: PresetEntity

    @MainActor
    func perform() async throws -> some IntentResult {
        let env = AppEnvironment.shared
        guard let presetConfig = env.presetStore.presets.first(where: { $0.id == preset.id }) else {
            throw ActivatePresetError.presetNotFound
        }
        await env.presetStore.activate(preset: presetConfig)
        if let error = env.presetStore.lastActivationError {
            throw ActivatePresetError.activationFailed(error)
        }
        return .result()
    }
}

enum ActivatePresetError: Error, CustomLocalizedStringResourceConvertible {
    case presetNotFound
    case activationFailed(String)

    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .presetNotFound:
            "Preset not found"
        case .activationFailed(let detail):
            "Failed to activate preset: \(detail)"
        }
    }
}
