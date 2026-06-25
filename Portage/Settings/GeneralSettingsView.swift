import ServiceManagement
import SwiftUI

struct GeneralSettingsView: View {
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled

    var body: some View {
        Form {
            Section("Startup") {
                Toggle("Launch at login", isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _, newValue in
                        do {
                            if newValue {
                                try SMAppService.mainApp.register()
                            } else {
                                try SMAppService.mainApp.unregister()
                            }
                        } catch {
                            launchAtLogin = SMAppService.mainApp.status == .enabled
                        }
                    }
            }

            Section("About") {
                LabeledContent("Version") {
                    Text(
                        Bundle.main.infoDictionary?["CFBundleShortVersionString"]
                            as? String ?? "—"
                    )
                }
                LabeledContent("Build") {
                    Text(
                        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "—"
                    )
                }
            }
        }
        .formStyle(.grouped)
    }
}
