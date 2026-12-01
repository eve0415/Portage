import AppIntents

struct ActivatePresetIntent: AppIntent {
    static let title: LocalizedStringResource = "Activate Preset"
    static let description: IntentDescription = "Switch monitors to a saved preset configuration"

    @Parameter(title: "Preset")
    var preset: PresetEntity

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let service = AppEnvironment.shared.automationService
        let result = try await service.activatePreset(query: preset.id.uuidString)
        return .result(value: "Activated \(result.presetName)")
    }
}
