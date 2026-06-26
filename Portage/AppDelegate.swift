import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var panelController: PanelController?
    private var hotkeyManager: HotkeyManager?
    private var screenObserver: Any?
    private var refreshTask: Task<Void, Never>?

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
        panel.onShow = {
            Task { await env.monitorStore.discover() }
        }
        panelController = panel

        hotkeyManager = HotkeyManager(panelController: panel, presetStore: env.presetStore)
        hotkeyManager?.registerPresetHotkeys()

        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.scheduleRefresh()
        }

        Task {
            await env.monitorStore.discover()
        }
    }

    private func scheduleRefresh() {
        refreshTask?.cancel()
        refreshTask = Task {
            try? await Task.sleep(for: .milliseconds(500))
            guard !Task.isCancelled else { return }
            await AppEnvironment.shared.monitorStore.discover()
        }
    }
}
