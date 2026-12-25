import Foundation
import Combine

@MainActor
final class BlocklistManager: ObservableObject {
    @Published private(set) var rules: [FilterRule] = []
    @Published private(set) var lastUpdated: Date?

    init() { loadBundledRules() }

    func loadBundledRules() {
        guard let url = Bundle.main.url(forResource: "DefaultDomains", withExtension: "txt"),
              let contents = try? String(contentsOf: url, encoding: .utf8) else { return }
        let domains = contents.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && !$0.hasPrefix("#") }
        rules = domains.map { FilterRule(domain: $0, category: .advertising) }
        lastUpdated = .now
    }

    func add(domain: String, category: FilterCategory = .custom) {
        let normalized = domain.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !normalized.isEmpty, !rules.contains(where: { $0.domain == normalized }) else { return }
        rules.append(FilterRule(domain: normalized, category: category))
    }

    func remove(at offsets: IndexSet) { rules.remove(atOffsets: offsets) }
}
