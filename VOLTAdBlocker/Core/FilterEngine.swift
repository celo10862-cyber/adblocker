import Foundation

/// Local domain matcher for app-side diagnostics and custom rule evaluation.
/// It does not intercept traffic or alter the system DNS resolver.
final class FilterEngine {
    private(set) var blockedDomains = Set<String>()
    private(set) var allowedDomains = Set<String>()

    func replaceBlockedDomains(_ domains: [String]) {
        blockedDomains = Set(domains.map(normalize).filter { !$0.isEmpty })
    }

    func addBlockedDomain(_ domain: String) { blockedDomains.insert(normalize(domain)) }
    func addAllowedDomain(_ domain: String) { allowedDomains.insert(normalize(domain)) }
    func removeAllowedDomain(_ domain: String) { allowedDomains.remove(normalize(domain)) }

    func shouldBlock(_ hostname: String) -> Bool {
        let host = normalize(hostname)
        guard !host.isEmpty else { return false }
        if matches(host, in: allowedDomains) { return false }
        return matches(host, in: blockedDomains)
    }

    private func matches(_ host: String, in domains: Set<String>) -> Bool {
        var candidate = host
        while true {
            if domains.contains(candidate) { return true }
            guard let dot = candidate.firstIndex(of: ".") else { return false }
            candidate = String(candidate[candidate.index(after: dot)...])
        }
    }

    private func normalize(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .trimmingCharacters(in: CharacterSet(charactersIn: "."))
    }
}
