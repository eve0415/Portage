import KeyboardShortcuts
import Observation

@MainActor
final class HotkeyManager {
    private let panelController: PanelController
    private let presetStore: PresetStore

    init(panelController: PanelController, presetStore: PresetStore) {
        self.panelController = panelController
        self.presetStore = presetStore
        registerAllHotkeys()
        observePresetChanges()
    }

    private func registerAllHotkeys() {
        KeyboardShortcuts.removeAllHandlers()

        KeyboardShortcuts.onKeyDown(for: .togglePanel) { [weak self] in
            self?.panelController.toggle()
        }

        for preset in presetStore.presets {
            guard let hotkeyName = preset.hotkeyName else { continue }
            let name = KeyboardShortcuts.Name(hotkeyName)
            let presetID = preset.id
            KeyboardShortcuts.onKeyDown(for: name) { [weak self] in
                guard let self else { return }
                Task { @MainActor in
                    guard let current = self.presetStore.presets.first(where: { $0.id == presetID }) else { return }
                    await self.presetStore.activate(preset: current)
                }
            }
        }
    }

    private func observePresetChanges() {
        withObservationTracking {
            _ = presetStore.presets
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in
                guard let self else { return }
                registerAllHotkeys()
                observePresetChanges()
            }
        }
    }
}
