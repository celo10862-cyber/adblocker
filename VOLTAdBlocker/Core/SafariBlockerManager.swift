import Foundation
import Combine
import SafariServices

@MainActor
final class SafariBlockerManager: ObservableObject {
    @Published private(set) var isEnabled = false
    @Published private(set) var status = "Checking Safari extension…"

    let extensionIdentifier = "com.celo10862.voltadblocker.SafariBlocker"

    func refresh() {
        SFContentBlockerManager.getStateOfContentBlocker(withIdentifier: extensionIdentifier) { [weak self] state, error in
            Task { @MainActor in
                if let error {
                    self?.status = "Safari status unavailable: \(error.localizedDescription)"
                    self?.isEnabled = false
                } else {
                    self?.isEnabled = state?.isEnabled ?? false
                    self?.status = self?.isEnabled == true ? "Safari blocker enabled" : "Enable it in Settings → Safari → Extensions"
                }
            }
        }
    }

    func reloadRules() {
        SFContentBlockerManager.reloadContentBlocker(withIdentifier: extensionIdentifier) { [weak self] error in
            Task { @MainActor in
                self?.status = error == nil ? "Safari rules reloaded" : "Reload failed: \(error!.localizedDescription)"
                self?.refresh()
            }
        }
    }
}
