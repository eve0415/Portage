import Foundation

nonisolated class ActivatePresetCommand: MainActorScriptCommand {
    @MainActor override func perform() {
        guard let presetQuery = directParameter as? String else {
            scriptErrorNumber = errOSAScriptError
            scriptErrorString = "Missing preset name"
            return
        }

        suspendExecution()

        Task {
            let service = AppEnvironment.shared.automationService
            do {
                let result = try await service.activatePreset(query: presetQuery)
                self.resumeExecution(withResult: "Activated \(result.presetName)")
            } catch {
                self.scriptErrorNumber = errOSAScriptError
                self.scriptErrorString = (error as? AutomationError)?.sanitizedDescription ?? error.localizedDescription
                self.resumeExecution(withResult: nil)
            }
        }
    }
}
