import Foundation

nonisolated class SwitchInputCommand: MainActorScriptCommand {
    @MainActor override func perform() {
        guard let monitorQuery = directParameter as? String else {
            scriptErrorNumber = errOSAScriptError
            scriptErrorString = "Missing monitor name or UUID"
            return
        }
        guard let inputLabel = evaluatedArguments?["to"] as? String else {
            scriptErrorNumber = errOSAScriptError
            scriptErrorString = "Missing input label (use 'to' parameter)"
            return
        }

        suspendExecution()

        Task {
            let service = AppEnvironment.shared.automationService
            do {
                let result = try await service.switchInput(
                    monitorQuery: monitorQuery, inputLabel: inputLabel
                )
                self.resumeExecution(
                    withResult: "Switched \(result.monitorName) to \(result.inputLabel)"
                )
            } catch {
                self.scriptErrorNumber = errOSAScriptError
                self.scriptErrorString = (error as? AutomationError)?.sanitizedDescription ?? error.localizedDescription
                self.resumeExecution(withResult: nil)
            }
        }
    }
}
