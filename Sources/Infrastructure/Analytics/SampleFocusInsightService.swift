import Foundation

struct SampleFocusInsightService: FocusInsightProviding {
    private let calendar: Calendar
    private let now: Date

    init(
        calendar: Calendar = .current,
        now: Date = Date()
    ) {
        self.calendar = calendar
        self.now = now
    }

    func loadInsights(for window: InsightTimeWindow) async throws -> FocusInsightSnapshot {
        let values = dataPoints(for: window)
        guard !values.isEmpty else {
            throw FocusInsightError.emptyDataset
        }

        let start = calendar.startOfDay(for: now)
        let entries = values.enumerated().map { index, minutes in
            let offset = values.count - index - 1
            let date = calendar.date(byAdding: .day, value: -offset, to: start) ?? start
            let target = window == .week ? 75 : 70
            return FocusSessionEntry(
                date: date,
                minutes: minutes,
                targetMinutes: target
            )
        }

        return FocusInsightSnapshot(
            window: window,
            entries: entries,
            generatedAt: now
        )
    }

    private func dataPoints(for window: InsightTimeWindow) -> [Int] {
        switch window {
        case .week:
            return [42, 58, 76, 63, 85, 91, 68]
        case .month:
            return [
                34, 41, 52, 60, 46, 58, 62, 71, 74, 65,
                54, 57, 69, 72, 81, 77, 64, 66, 73, 79,
                88, 91, 84, 76, 69, 71, 83, 87, 93, 78
            ]
        }
    }
}
