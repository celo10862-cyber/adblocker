import SwiftUI

struct AboutView: View {
    var body: some View {
        List {
            Section("What this app does") {
                Text("System-wide DNS filtering routes DNS lookups through AdGuard's public encrypted DNS resolver. Known advertising and tracking domains may be blocked across apps.")
                Text("Safari uses Apple's content-blocker extension with bundled declarative rules.")
            }
            Section("Limitations") {
                Text("The DNS Settings API does not expose per-domain query logs or exact blocked-request counts to this app.")
                Text("Ads served from the same domain as wanted content, first-party ads, and ads inside some social/video apps may not be blocked.")
                Text("This app does not decrypt HTTPS, install certificates, inspect packet payloads, or bypass app protections.")
                Text("A separate VPN, DNS profile, managed-device policy, or carrier configuration may conflict with this DNS configuration.")
                Text("DNS configuration availability depends on Apple's Network Extension entitlement and the provisioning profile used to sign the app.")
            }
            Section("Privacy") {
                Text("The app stores its allowlist locally in UserDefaults. DNS queries are sent to the selected external resolver under that provider's privacy policy.")
            }
        }.navigationTitle("About & privacy")
    }
}
