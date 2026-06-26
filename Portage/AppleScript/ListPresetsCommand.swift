import Foundation

class ListPresetsCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        suspendExecution()

        Task { @MainActor in
            let service = AppEnvironment.shared.automationService
            let presets = service.listPresets()
            let records: [NSDictionary] = presets.map { preset in
                [
                    "name": preset.name,
                    "id": preset.id.uuidString,
                ] as NSDictionary
            }
            self.resumeExecution(withResult: records as NSArray)
        }

        return nil
    }
}
