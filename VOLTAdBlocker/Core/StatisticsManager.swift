import Foundation
import Combine

@MainActor
final class StatisticsManager: ObservableObject {
    @Published private(set) var stats = BlockStatistics()

    func setSafariRuleCount(_ count: Int) {
        stats.safariRulesLoaded = count
        stats.lastUpdated = .now
    }

    func recordLocalMatch() {
        stats.locallyMatchedDomains += 1
        stats.lastUpdated = .now
    }
}
