import Foundation

protocol FocusInsightProviding: Sendable {
    func loadInsights(for window: InsightTimeWindow) async throws -> FocusInsightSnapshot
}
