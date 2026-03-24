## 2026-03-24 - Prevent Redundant AI API Calls in TabView
**Learning:** TabView triggers .onAppear on its child views every time the user switches tabs, which leads to redundant execution of expensive operations like network requests or AI generation.
**Action:** Guard expensive operations inside .onAppear with a state flag (e.g., @State private var hasLoaded) to prevent redundant executions and optimize performance.
