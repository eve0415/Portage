import Foundation

/// Bridges `NSScriptCommand`'s nonisolated entry point onto the main actor.
/// Cocoa Scripting dispatches commands on the main thread; `assumeIsolated` traps if that ever changes.
nonisolated class MainActorScriptCommand: NSScriptCommand {
    override final func performDefaultImplementation() -> Any? {
        nonisolated(unsafe) let command = self
        MainActor.assumeIsolated { command.perform() }
        return nil
    }

    /// Validates arguments, then either sets a script error or suspends and later resumes execution.
    @MainActor func perform() {
        fatalError("Subclasses must override perform()")
    }
}
