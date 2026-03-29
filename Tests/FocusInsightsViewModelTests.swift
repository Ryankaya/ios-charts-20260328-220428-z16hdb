import Foundation
import Testing
@testable import ios_charts_20260328_220428_z16hdb

@MainActor
struct FocusInsightsViewModelTests {
    @Test
    func initialLoadPopulatesEntries() async {
        let snapshot = FocusInsightSnapshot(
            window: .week,
            entries: [
                FocusSessionEntry(date: .now, minutes: 45, targetMinutes: 75),
                FocusSessionEntry(date: .now, minutes: 80, targetMinutes: 75)
            ],
            generatedAt: Date(timeIntervalSince1970: 1_700_000_000)
        )

        let viewModel = FocusInsightsViewModel(
            useCase: MockLoadFocusInsightsUseCase(results: [.week: .success(snapshot)])
        )

        await viewModel.loadInitialSnapshot()

        #expect(viewModel.entries.count == 2)
        #expect(viewModel.averageMinutes == 62.5)
        #expect(viewModel.completionCount == 1)
        #expect(viewModel.errorMessage == nil)
    }

    @Test
    func selectWindowLoadsRequestedDataset() async {
        let monthSnapshot = FocusInsightSnapshot(
            window: .month,
            entries: [
                FocusSessionEntry(date: .now, minutes: 70, targetMinutes: 70)
            ],
            generatedAt: .now
        )

        let recorder = RecordingLoadFocusInsightsUseCase(snapshot: monthSnapshot)
        let viewModel = FocusInsightsViewModel(useCase: recorder)

        await viewModel.selectWindow(.month)

        #expect(await recorder.requestedWindow() == .month)
        #expect(viewModel.selectedWindow == .month)
        #expect(viewModel.entries.count == 1)
    }

    @Test
    func loadSurfacesDomainErrors() async {
        let viewModel = FocusInsightsViewModel(
            useCase: MockLoadFocusInsightsUseCase(results: [.week: .failure(FocusInsightError.emptyDataset)])
        )

        await viewModel.loadInitialSnapshot()

        #expect(viewModel.entries.isEmpty)
        #expect(viewModel.errorMessage == FocusInsightError.emptyDataset.errorDescription)
        #expect(viewModel.statusMessage == "Unable to load chart data.")
    }
}

private actor RecordingLoadFocusInsightsUseCase: LoadFocusInsightsExecuting {
    private let snapshot: FocusInsightSnapshot
    private var lastWindow: InsightTimeWindow?

    init(snapshot: FocusInsightSnapshot) {
        self.snapshot = snapshot
    }

    func execute(window: InsightTimeWindow) async throws -> FocusInsightSnapshot {
        lastWindow = window
        return snapshot
    }

    func requestedWindow() -> InsightTimeWindow? {
        lastWindow
    }
}

private struct MockLoadFocusInsightsUseCase: LoadFocusInsightsExecuting {
    let results: [InsightTimeWindow: Result<FocusInsightSnapshot, Error>]

    func execute(window: InsightTimeWindow) async throws -> FocusInsightSnapshot {
        try results[window, default: .failure(FocusInsightError.emptyDataset)].get()
    }
}
