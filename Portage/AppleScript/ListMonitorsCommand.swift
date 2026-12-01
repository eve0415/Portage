import Foundation

nonisolated class ListMonitorsCommand: MainActorScriptCommand {
    @MainActor override func perform() {
        suspendExecution()

        Task {
            let service = AppEnvironment.shared.automationService
            let monitors = await service.listMonitors()
            let records = monitors.map { monitor -> [String: String] in
                [
                    "name": monitor.name,
                    "id": monitor.id,
                    "currentInput": monitor.currentInput ?? "Unknown",
                    "availableInputs": monitor.availableInputs.joined(separator: ", "),
                ]
            }
            self.resumeExecution(withResult: records)
        }
    }
}
