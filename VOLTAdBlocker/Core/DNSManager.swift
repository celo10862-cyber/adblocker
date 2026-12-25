import Foundation
import Combine
import NetworkExtension

@MainActor
final class DNSManager: ObservableObject {
    @Published private(set) var isConfigured = false
    @Published private(set) var isEnabled = false
    @Published private(set) var status = "Checking DNS configuration…"

    private let manager = NEDNSSettingsManager.shared()
    private let resolverURL = URL(string: "https://dns.adguard-dns.com/dns-query")!
    private let resolverAddresses = ["94.140.14.14", "94.140.15.15"]

    func refresh() async {
        do {
            try await loadPreferences()
            isConfigured = manager.dnsSettings != nil
            isEnabled = manager.isEnabled
            status = isEnabled ? "DNS protection enabled" :
                (isConfigured ? "Configuration installed; enable it in Settings" : "Not configured")
        } catch {
            status = "DNS status unavailable: \(error.localizedDescription)"
        }
    }

    func install() async {
        do {
            try await loadPreferences()
            let settings = NEDNSOverHTTPSSettings(servers: resolverAddresses)
            settings.serverURL = resolverURL
            manager.localizedDescription = "VOLT AdBlocker — AdGuard DNS"
            manager.dnsSettings = settings
            try await savePreferences()
            await refresh()
            status = "DNS profile saved. Enable VOLT AdBlocker in iOS Settings."
        } catch {
            status = "Could not install DNS: \(error.localizedDescription)"
        }
    }

    func remove() async {
        do {
            try await loadPreferences()
            try await removePreferences()
            isConfigured = false
            isEnabled = false
            status = "VOLT DNS configuration removed"
        } catch {
            status = "Could not remove DNS: \(error.localizedDescription)"
        }
    }

    private func loadPreferences() async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            manager.loadFromPreferences { error in
                if let error { continuation.resume(throwing: error) }
                else { continuation.resume(returning: ()) }
            }
        }
    }

    private func savePreferences() async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            manager.saveToPreferences { error in
                if let error { continuation.resume(throwing: error) }
                else { continuation.resume(returning: ()) }
            }
        }
    }

    private func removePreferences() async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            manager.removeFromPreferences { error in
                if let error { continuation.resume(throwing: error) }
                else { continuation.resume(returning: ()) }
            }
        }
    }
}
