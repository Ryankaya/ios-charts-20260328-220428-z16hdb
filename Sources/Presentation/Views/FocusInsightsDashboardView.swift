import Charts
import SwiftUI

struct FocusInsightsDashboardView: View {
    @StateObject private var viewModel: FocusInsightsViewModel
    private let chartDateFormatter = Self.makeChartDateFormatter()

    init(viewModel: @autoclosure @escaping () -> FocusInsightsViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel())
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    headerSection
                    windowPickerSection
                    chartSection
                    summarySection
                    breakdownSection
                }
                .padding(20)
            }
            .navigationTitle("Charts")
            .task {
                await viewModel.loadInitialSnapshot()
            }
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Focus Analytics")
                .font(.title2.weight(.semibold))
            Text("Demonstrates `Chart`, `BarMark`, `LineMark`, and `RuleMark` in a production-style MVVM dashboard.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var windowPickerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Window")
                .font(.headline)

            HStack(spacing: 12) {
                ForEach(InsightTimeWindow.allCases) { window in
                    Button {
                        Task {
                            await viewModel.selectWindow(window)
                        }
                    } label: {
                        Text(window.title)
                            .font(.subheadline.weight(.semibold))
                            .padding(.vertical, 10)
                            .frame(maxWidth: .infinity)
                            .background(
                                window == viewModel.selectedWindow ? Color.accentColor.opacity(0.18) : Color(.secondarySystemBackground),
                                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var chartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Daily Minutes")
                    .font(.headline)
                Spacer()
                if viewModel.isLoading {
                    ProgressView()
                }
            }

            Chart(viewModel.entries) { entry in
                BarMark(
                    x: .value("Day", entry.date),
                    y: .value("Minutes", entry.minutes)
                )
                .foregroundStyle(entry.metGoal ? Color.accentColor.gradient : Color.orange.gradient)
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

                LineMark(
                    x: .value("Day", entry.date),
                    y: .value("Target", entry.targetMinutes)
                )
                .foregroundStyle(.secondary)
                .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [4, 4]))

                RuleMark(y: .value("Average", viewModel.averageMinutes))
                    .foregroundStyle(.pink)
                    .lineStyle(StrokeStyle(lineWidth: 1))
                    .annotation(position: .top, alignment: .leading) {
                        Text("Avg \(Int(viewModel.averageMinutes))m")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.pink)
                    }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: viewModel.selectedWindow == .week ? .day : .weekOfMonth)) { value in
                    AxisValueLabel(format: .dateTime.weekday(.abbreviated), centered: true)
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading)
            }
            .frame(height: 280)
            .padding(12)
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))

            Text(viewModel.statusMessage)
                .font(.footnote)
                .foregroundStyle(.secondary)

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.red)
            }

            Text("Last updated: \(viewModel.lastUpdatedText)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var summarySection: some View {
        HStack(spacing: 12) {
            summaryCard(
                title: "Average",
                value: "\(Int(viewModel.averageMinutes))m",
                subtitle: "Per day"
            )
            summaryCard(
                title: "Goal Days",
                value: "\(viewModel.completionCount)",
                subtitle: "On target"
            )
            summaryCard(
                title: "Best Day",
                value: viewModel.bestDay.map { "\($0.minutes)m" } ?? "--",
                subtitle: viewModel.bestDay.map { chartDateFormatter.string(from: $0.date) } ?? "Unavailable"
            )
        }
    }

    private var breakdownSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Breakdown")
                .font(.headline)

            ForEach(viewModel.entries.reversed()) { entry in
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(chartDateFormatter.string(from: entry.date))
                            .font(.subheadline.weight(.semibold))
                        Text(entry.metGoal ? "Goal met" : "Below target")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("\(entry.minutes)m")
                        .font(.subheadline.weight(.semibold))
                    Text("/ \(entry.targetMinutes)m")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(14)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
    }

    private func summaryCard(
        title: String,
        value: String,
        subtitle: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title3.weight(.semibold))
            Text(subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private static func makeChartDateFormatter() -> DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE d"
        return formatter
    }
}
