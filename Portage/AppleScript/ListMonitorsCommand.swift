import Foundation

class ListMonitorsCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        suspendExecution()

        Task { @MainActor in
            let service = AppEnvironment.shared.automationService
            let monitors = await service.listMonitors()
            let records: [NSDictionary] = monitors.map { monitor in
                [
                    "name": monitor.name,
                    "id": monitor.id,
                    "currentInput": monitor.currentInput ?? "Unknown",
                    "availableInputs": monitor.availableInputs.joined(separator: ", "),
                ] as NSDictionary
            }
            self.resumeExecution(withResult: records as NSArray)
        }

        return nil
    }
}
