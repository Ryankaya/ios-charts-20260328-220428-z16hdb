import Foundation

struct FocusInsightSnapshot: Equatable, Sendable {
    let window: InsightTimeWindow
    let entries: [FocusSessionEntry]
    let generatedAt: Date
}
