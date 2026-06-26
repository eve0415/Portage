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

    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            guard let action = URLRouter.parse(url) else { continue }
            Task {
                await handleURLAction(action)
            }
        }
    }

    private func handleURLAction(_ action: URLAction) async {
        let env = AppEnvironment.shared
        switch action {
        case .activatePreset(let name, let id):
            let query = id ?? name ?? ""
            do {
                let result = try await env.automationService.activatePreset(query: query)
                env.toastState.show("Activated \(result.presetName)")
            } catch {
                env.toastState.show(error.localizedDescription, isError: true)
            }
        case .switchInput(let monitor, let input):
            do {
                let result = try await env.automationService.switchInput(
                    monitorQuery: monitor, inputLabel: input
                )
                env.toastState.show("Switched \(result.monitorName) to \(result.inputLabel)")
            } catch {
                env.toastState.show(error.localizedDescription, isError: true)
            }
        case .listMonitors, .listPresets:
            panelController?.show()
        case .unknown(let path):
            env.toastState.show("Unknown command: \(path)", isError: true)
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
