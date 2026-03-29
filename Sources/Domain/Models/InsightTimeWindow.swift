import Foundation

enum InsightTimeWindow: String, CaseIterable, Identifiable, Sendable {
    case week
    case month

    var id: String { rawValue }

    var title: String {
        switch self {
        case .week:
            return "7 Days"
        case .month:
            return "30 Days"
        }
    }

    var dayCount: Int {
        switch self {
        case .week:
            return 7
        case .month:
            return 30
        }
    }
}
