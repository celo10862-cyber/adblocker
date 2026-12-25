import Foundation
import Combine

/// Generates a legacy, user-installable encrypted DNS profile.
/// The app cannot detect whether a manually installed profile is active.
@MainActor
final class DNSManager: ObservableObject {
    @Published private(set) var isConfigured = false
    @Published private(set) var isEnabled = false
    @Published private(set) var status = "DNS profile has not been generated."
    @Published private(set) var profileURL: URL?

    private let resolverURL = "https://dns.adguard-dns.com/dns-query"

    func refresh() async {
        isConfigured = false
        isEnabled = false
        status = "Manual DNS profile status cannot be verified inside VOLT. Check iOS Settings."
    }

    func generateProfile() {
        do {
            let profileUUID = UUID().uuidString
            let dnsUUID = UUID().uuidString
            let dnsPayload: [String: Any] = [
                "PayloadType": "com.apple.dnsSettings.managed",
                "PayloadVersion": 1,
                "PayloadIdentifier": "com.celo10862.voltadblocker.dns",
                "PayloadUUID": dnsUUID,
                "PayloadDisplayName": "VOLT AdBlocker — AdGuard DNS",
                "PayloadEnabled": true,
                "DNSSettings": [
                    "DNSProtocol": "HTTPS",
                    "ServerURL": resolverURL,
                    "ServerAddresses": ["94.140.14.14", "94.140.15.15"]
                ]
            ]
            let profile: [String: Any] = [
                "PayloadType": "Configuration",
                "PayloadVersion": 1,
                "PayloadIdentifier": "com.celo10862.voltadblocker.dnsprofile",
                "PayloadUUID": profileUUID,
                "PayloadDisplayName": "VOLT AdBlocker DNS",
                "PayloadDescription": "Encrypted DNS using AdGuard DNS. The legacy DNS profile payload is deprecated on iOS 27 and may not install.",
                "PayloadContent": [dnsPayload]
            ]
            let data = try PropertyListSerialization.data(fromPropertyList: profile, format: .xml, options: 0)
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("VOLT-AdGuard-DNS.mobileconfig")
            try data.write(to: url, options: .atomic)
            profileURL = url
            isConfigured = false
            isEnabled = false
            status = "Profile generated. Share it and install it through iOS Settings. iOS 27 may reject this deprecated profile format."
        } catch {
            profileURL = nil
            status = "Could not generate DNS profile: \\(error.localizedDescription)"
        }
    }

    func remove() async {
        profileURL = nil
        isConfigured = false
        isEnabled = false
        status = "Remove an installed profile in Settings → General → VPN & Device Management."
    }
}
