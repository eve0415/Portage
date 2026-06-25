import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var panelController: PanelController?
    private var hotkeyManager: HotkeyManager?

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard !ProcessInfo.processInfo.environment.keys.contains("XCTestBundlePath") else { return }

        let env = AppEnvironment.shared

        let panel = PanelController()
        panel.setContent(
            PanelContentView(
                monitorStore: env.monitorStore,
                presetStore: env.presetStore,
                toastState: env.toastState,
                onDismiss: { [weak panel] in panel?.hide() }
            )
        )
        panelController = panel

        hotkeyManager = HotkeyManager(panelController: panel, presetStore: env.presetStore)
        hotkeyManager?.registerPresetHotkeys()

        Task {
            await env.monitorStore.discover()
        }

    }
}
