# ios-charts-20260328-220428-z16hdb

A production-style SwiftUI iOS sample that demonstrates **Swift Charts** with a compact focus analytics dashboard using MVVM architecture.

## Feature Focus

- Framework: `Charts`
- APIs showcased: `Chart`, `BarMark`, `LineMark`, `RuleMark`

## Architecture

- `Sources/Domain`: chart entries, time-window selection, and analytics snapshot models
- `Sources/Application`: insight loading use case and `FocusInsightsViewModel`
- `Sources/Infrastructure`: deterministic sample analytics provider for week/month datasets
- `Sources/Presentation`: SwiftUI dashboard with a chart, summary cards, and daily breakdown rows
- `Sources/App`: composition root and app entry point
- `Tests`: view model coverage for initial load, window switching, and error handling

## How It Works

- Starts with a 7-day focus trend and lets you swap to a 30-day view.
- Uses `BarMark` for daily minutes, `LineMark` for the rolling target, and `RuleMark` for the average line.
- Keeps chart state in the view model while the dataset provider stays isolated in infrastructure code.

## Apple Documentation Used

- https://developer.apple.com/documentation/charts
- https://developer.apple.com/documentation/charts/barmark
- https://developer.apple.com/documentation/charts/linemark
- https://developer.apple.com/documentation/charts/rulemark

## Build

```bash
xcodegen generate
xcodebuild -project ios-charts-20260328-220428-z16hdb.xcodeproj -scheme ios-charts-20260328-220428-z16hdb -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO build
```
