## 2024-05-24 - Redundant API Calls in TabView
**Learning:** In SwiftUI, `TabView` triggers `.onAppear` on its child views every time the user switches tabs. Unchecked, this results in repeated, redundant execution of expensive operations like network requests or AI generation.
**Action:** Guard expensive operations inside `.onAppear` with a state flag (e.g., `@State private var hasLoaded`) to prevent redundant executions on tab switch.
