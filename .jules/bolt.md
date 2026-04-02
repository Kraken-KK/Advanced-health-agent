## 2026-04-02 - Prevent redundant API calls in TabView
**Learning:** In SwiftUI, `TabView` triggers `.onAppear` on its child views every time the user switches tabs.
**Action:** Guard expensive operations (like API calls) inside `.onAppear` with a state flag (e.g., `@State private var hasLoaded`) to prevent redundant executions.
