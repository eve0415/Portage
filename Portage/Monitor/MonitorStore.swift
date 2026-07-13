import Foundation
import Observation
import os

private let logger = Logger(subsystem: "net.eve0415.Portage", category: "monitor")

@Observable
@MainActor
final class MonitorStore {
    private(set) var monitors: [MonitorConfig] = []
    private let ddcService: any DDCService
    private let defaults: UserDefaults
    private var discoveryTask: Task<Void, Never>?

    var isDiscovering = false

    init(ddcService: any DDCService, defaults: UserDefaults = .standard) {
        self.ddcService = ddcService
        self.defaults = defaults
        loadPersistedConfigs()
    }

    func discover() async {
        if let discoveryTask {
            await discoveryTask.value
            return
        }

        isDiscovering = true
        let task = Task { @MainActor in
            await self.performDiscovery()
        }
        discoveryTask = task

        await task.value

        discoveryTask = nil
        isDiscovering = false
    }

    private func performDiscovery() async {
        logger.info("Starting monitor discovery")

        do {
            let displays = try await ddcService.discoverDisplays()
            var updatedMonitors: [MonitorConfig] = []

            for display in displays {
                if var existing = monitors.first(where: { $0.edidUUID == display.edidUUID }) {
                    do {
                        let result = try await ddcService.readVCP(VCP_INPUT_SOURCE, display: display.edidUUID)
                        existing.currentInputValue = result.current
                    } catch {
                        existing.currentInputValue = nil
                        logger.warning("Failed to read input for \(display.productName, privacy: .public) (\(display.edidUUID, privacy: .public)): \(error.localizedDescription, privacy: .public)")
                    }
                    updatedMonitors.append(existing)
                } else {
                    let mappings = ManufacturerInputTable.defaultMappings(for: display.manufacturer)
                    var config = MonitorConfig(
                        edidUUID: display.edidUUID,
                        alphanumericSerial: display.alphanumericSerial,
                        displayName: display.productName,
                        manufacturer: display.manufacturer,
                        inputMappings: mappings
                    )
                    do {
                        let result = try await ddcService.readVCP(VCP_INPUT_SOURCE, display: display.edidUUID)
                        config.currentInputValue = result.current
                    } catch {
                        logger.warning("Failed to read input for \(display.productName, privacy: .public) (\(display.edidUUID, privacy: .public)): \(error.localizedDescription, privacy: .public)")
                    }
                    updatedMonitors.append(config)
                }
            }

            monitors = updatedMonitors
            persistConfigs()
            logger.info("Discovery complete: \(updatedMonitors.count) monitors")
        } catch {
            for index in monitors.indices {
                monitors[index].currentInputValue = nil
            }
            persistConfigs()
            logger.error("Discovery failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    func switchInput(monitorID: String, to inputValue: UInt16) async throws {
        await discover()

        if let current = monitors.first(where: { $0.edidUUID == monitorID })?.currentInputValue,
           current == inputValue { return }

        do {
            try await ddcService.writeVCP(VCP_INPUT_SOURCE, value: inputValue, display: monitorID)
        } catch {
            try await Task.sleep(for: .milliseconds(200))
            try await ddcService.writeVCP(VCP_INPUT_SOURCE, value: inputValue, display: monitorID)
        }

        if let idx = monitors.firstIndex(where: { $0.edidUUID == monitorID }) {
            monitors[idx].currentInputValue = inputValue
            persistConfigs()
        }

        try await Task.sleep(for: .milliseconds(500))

        do {
            let result = try await ddcService.readVCP(VCP_INPUT_SOURCE, display: monitorID)
            if result.current != inputValue,
               let idx = monitors.firstIndex(where: { $0.edidUUID == monitorID })
            {
                monitors[idx].currentInputValue = result.current
                persistConfigs()
                throw DDCError.switchRejected(
                    monitor: monitorID, requested: inputValue, actual: result.current
                )
            }
        } catch let error as DDCError where error.isSwitchRejected {
            throw error
        } catch {
            logger.warning("Post-switch verify failed for \(monitorID, privacy: .public): \(error.localizedDescription, privacy: .public)")
        }
    }

    func updateInputMappings(monitorID: String, mappings: [InputMapping]) {
        if let idx = monitors.firstIndex(where: { $0.edidUUID == monitorID }) {
            monitors[idx].inputMappings = mappings
            persistConfigs()
        }
    }

    func updateDisplayName(monitorID: String, name: String) {
        if let idx = monitors.firstIndex(where: { $0.edidUUID == monitorID }) {
            monitors[idx].displayName = name
            persistConfigs()
        }
    }

    func currentInputLabel(for monitor: MonitorConfig) -> String? {
        guard let value = monitor.currentInputValue else { return nil }
        return monitor.inputMappings.first(where: { $0.ddcValue == value })?.label
    }

    private func persistConfigs() {
        if let data = try? JSONEncoder().encode(monitors) {
            defaults.set(data, forKey: "monitorConfigs")
        }
    }

    private func loadPersistedConfigs() {
        guard let data = defaults.data(forKey: "monitorConfigs"),
              let configs = try? JSONDecoder().decode([MonitorConfig].self, from: data) else { return }
        monitors = configs
    }
}
