import Foundation

enum AppContainer {
    @MainActor
    static func makeFocusInsightsViewModel() -> FocusInsightsViewModel {
        let service = SampleFocusInsightService()
        let useCase = LoadFocusInsightsUseCase(service: service)
        return FocusInsightsViewModel(useCase: useCase)
    }
}
