import Foundation

struct BlockStatistics: Codable {
    var safariRulesLoaded: Int = 0
    var locallyMatchedDomains: Int = 0
    var lastUpdated: Date = .now
    // DNS Settings does not expose per-query telemetry to the host app.
    // Do not present these counters as system-wide requests blocked.
}
