import SwiftUI

@main
struct PortageApp: App {
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate

    private var env: AppEnvironment { .shared }

    var body: some Scene {
        MenuBarExtra {
            MenuBarView(
                monitorStore: env.monitorStore,
                presetStore: env.presetStore
            )
        } label: {
            Image("MenubarIcon")
                .renderingMode(.template)
                .accessibilityLabel("Portage")
        }

        Settings {
            SettingsView(
                monitorStore: env.monitorStore,
                presetStore: env.presetStore
            )
        }
    }
}
