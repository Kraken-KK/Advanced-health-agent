## 2026-03-22 - Prevent Redundant API Calls on TabView Switch
**Learning:** In SwiftUI, `TabView` triggers `.onAppear` on its child views every time the user switches tabs, which can cause unexpected redundant, expensive API calls if not guarded.
**Action:** Guard expensive operations (like API calls) inside `.onAppear` with a state flag (e.g., `@State private var hasLoaded`) to prevent redundant executions.
