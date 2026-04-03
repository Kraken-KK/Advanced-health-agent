## 2026-04-03 - Prevent Redundant API Calls on Tab Switch
**Learning:** SwiftUI's `TabView` triggers `.onAppear` on its child views every time the user switches tabs, causing redundant expensive operations (like API calls) if not guarded.
**Action:** Guard expensive operations inside `.onAppear` with a state flag (e.g., `@State private var hasLoaded`) to prevent redundant executions.
