## 2026-03-27 - TabView .onAppear Redundant API Calls
**Learning:** SwiftUI's TabView triggers .onAppear on its child views every time the user switches tabs, leading to redundant and expensive API calls if not guarded.
**Action:** Guard expensive operations (like API calls) inside .onAppear with a state flag (e.g., @State private var hasLoaded = false) to prevent redundant executions.
