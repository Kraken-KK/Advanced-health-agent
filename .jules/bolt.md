## 2024-05-24 - TabView onAppear Redundant API Calls
**Learning:** SwiftUI `TabView` triggers `.onAppear` repeatedly on tab switches. Expensive operations like API calls inside `.onAppear` cause unnecessary network requests and backend load if left unguarded.
**Action:** Guard expensive operations in `.onAppear` with a state check (e.g., `@State private var hasLoaded = false`) to ensure they only run once per lifecycle, preventing redundant execution on tab switch.
