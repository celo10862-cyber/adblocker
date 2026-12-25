import SwiftUI

struct SafariStatusView: View {
    @ObservedObject var manager: SafariBlockerManager
    var body: some View {
        Form {
            Section("Safari content blocker") {
                Label(manager.status, systemImage: manager.isEnabled ? "checkmark.circle.fill" : "info.circle")
                Button("Check status") { manager.refresh() }
                Button("Reload Safari rules") { manager.reloadRules() }
            }
            Section("Enable manually") {
                Text("Open iOS Settings → Apps → Safari → Extensions, then enable VOLT AdBlocker. Menu wording may differ by iOS version.")
            }
        }.navigationTitle("Safari protection")
    }
}
