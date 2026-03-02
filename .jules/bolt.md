
## 2026-03-02 - Prevent Redundant API Calls in SwiftUI TabView
**Learning:** In SwiftUI, `.onAppear` triggers every time a user switches to a tab within a `TabView`. Placing expensive operations (like AI API calls) directly inside `.onAppear` without guarding them leads to redundant network requests, wasting resources and degrading UX.
**Action:** Always guard expensive operations inside `.onAppear` with a state variable (e.g., `@State private var hasLoaded = false`) when used within a `TabView`, ensuring the operation only runs once per session unless explicitly refreshed.
