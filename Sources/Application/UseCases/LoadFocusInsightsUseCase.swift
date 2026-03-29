import Foundation

protocol LoadFocusInsightsExecuting: Sendable {
    func execute(window: InsightTimeWindow) async throws -> FocusInsightSnapshot
}

struct LoadFocusInsightsUseCase: LoadFocusInsightsExecuting {
    private let service: any FocusInsightProviding

    init(service: any FocusInsightProviding) {
        self.service = service
    }

    func execute(window: InsightTimeWindow) async throws -> FocusInsightSnapshot {
        try await service.loadInsights(for: window)
    }
}
