import SwiftUI

@main
struct ChartsAnalyticsApp: App {
    var body: some Scene {
        WindowGroup {
            FocusInsightsDashboardView(viewModel: AppContainer.makeFocusInsightsViewModel())
        }
    }
}
