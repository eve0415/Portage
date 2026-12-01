import Foundation

nonisolated class ListPresetsCommand: MainActorScriptCommand {
    @MainActor override func perform() {
        suspendExecution()

        Task {
            let service = AppEnvironment.shared.automationService
            let presets = service.listPresets()
            let records = presets.map { preset -> [String: String] in
                [
                    "name": preset.name,
                    "id": preset.id.uuidString,
                ]
            }
            self.resumeExecution(withResult: records)
        }
    }
}
