import KeyboardShortcuts

@MainActor
final class HotkeyManager {
    private let panelController: PanelController
    private let presetStore: PresetStore

    init(panelController: PanelController, presetStore: PresetStore) {
        self.panelController = panelController
        self.presetStore = presetStore
        setupPanelHotkey()
    }

    private func setupPanelHotkey() {
        KeyboardShortcuts.onKeyDown(for: .togglePanel) { [weak self] in
            self?.panelController.toggle()
        }
    }

    func registerPresetHotkeys() {
        for preset in presetStore.presets {
            guard let hotkeyName = preset.hotkeyName else { continue }
            let name = KeyboardShortcuts.Name(hotkeyName)
            KeyboardShortcuts.onKeyDown(for: name) { [weak self] in
                guard let self else { return }
                Task { @MainActor in
                    await self.presetStore.activate(preset: preset)
                }
            }
        }
    }
}
