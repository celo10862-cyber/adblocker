import Foundation

enum FilterCategory: String, CaseIterable, Identifiable, Codable {
    case advertising, tracking, malware, scam, custom
    var id: String { rawValue }
    var title: String { rawValue.capitalized }
}

struct FilterRule: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var domain: String
    var category: FilterCategory
    var isEnabled: Bool = true
}
