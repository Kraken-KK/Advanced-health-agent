## 2026-03-30 - TabView .onAppear and ForEach allocations
**Learning:** SwiftUI `TabView` triggers `.onAppear` every time a user switches tabs. If expensive operations (like API calls) are placed inside without a state guard, they run redundantly. Furthermore, initializing complex objects like `LinearGradient` inside a `ForEach` causes redundant allocations.
**Action:** Guard expensive `.onAppear` calls with `@State private var hasLoaded = false`. Move complex objects out of `ForEach` loops and `body` into `private let` properties.
