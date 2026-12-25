import Foundation
import Combine

@MainActor
final class WhitelistManager: ObservableObject {
    @Published private(set) var domains: [String] = []
    private let key = "volt.allowedDomains"

    init() { domains = UserDefaults.standard.stringArray(forKey: key) ?? [] }

    func add(_ domain: String) {
        let value = domain.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !value.isEmpty, !domains.contains(value) else { return }
        domains.append(value)
        save()
    }

    func remove(at offsets: IndexSet) { domains.remove(atOffsets: offsets); save() }
    private func save() { UserDefaults.standard.set(domains, forKey: key) }
}
