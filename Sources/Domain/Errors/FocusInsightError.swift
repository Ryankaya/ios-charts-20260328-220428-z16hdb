import Foundation

enum FocusInsightError: LocalizedError, Equatable {
    case emptyDataset

    var errorDescription: String? {
        switch self {
        case .emptyDataset:
            return "No chart data is available for this window."
        }
    }
}
