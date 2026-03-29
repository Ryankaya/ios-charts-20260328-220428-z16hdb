import Foundation

@MainActor
final class FocusInsightsViewModel: ObservableObject {
    @Published private(set) var selectedWindow: InsightTimeWindow
    @Published private(set) var entries: [FocusSessionEntry] = []
    @Published private(set) var statusMessage = "Loading focus analytics..."
    @Published private(set) var errorMessage: String?
    @Published private(set) var isLoading = false
    @Published private(set) var lastUpdatedText = "Not loaded yet"

    private let useCase: any LoadFocusInsightsExecuting
    private let dateFormatter: DateFormatter

    init(
        useCase: any LoadFocusInsightsExecuting,
        initialWindow: InsightTimeWindow = .week,
        dateFormatter: DateFormatter = FocusInsightsViewModel.makeDateFormatter()
    ) {
        self.useCase = useCase
        self.selectedWindow = initialWindow
        self.dateFormatter = dateFormatter
    }

    var averageMinutes: Double {
        guard !entries.isEmpty else {
            return 0
        }

        let total = entries.reduce(0) { $0 + $1.minutes }
        return Double(total) / Double(entries.count)
    }

    var bestDay: FocusSessionEntry? {
        entries.max(by: { $0.minutes < $1.minutes })
    }

    var completionCount: Int {
        entries.filter(\.metGoal).count
    }

    func loadInitialSnapshot() async {
        guard entries.isEmpty else {
            return
        }

        await load(window: selectedWindow)
    }

    func selectWindow(_ window: InsightTimeWindow) async {
        guard window != selectedWindow else {
            return
        }

        selectedWindow = window
        await load(window: window)
    }

    private func load(window: InsightTimeWindow) async {
        isLoading = true
        errorMessage = nil
        statusMessage = "Loading \(window.title.lowercased()) analytics..."

        defer {
            isLoading = false
        }

        do {
            let snapshot = try await useCase.execute(window: window)
            entries = snapshot.entries
            lastUpdatedText = dateFormatter.string(from: snapshot.generatedAt)
            statusMessage = "Showing \(snapshot.entries.count) days of \(window.title.lowercased()) focus data."
        } catch let domainError as FocusInsightError {
            entries = []
            errorMessage = domainError.errorDescription
            statusMessage = "Unable to load chart data."
        } catch {
            entries = []
            errorMessage = "Unexpected analytics error."
            statusMessage = "Unable to load chart data."
        }
    }

    nonisolated private static func makeDateFormatter() -> DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }
}
