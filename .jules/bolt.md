## 2024-05-16 - Prevent Redundant API Calls on TabView Switch
**Learning:** In SwiftUI, `TabView` triggers `.onAppear` on every single tab switch. If `.onAppear` contains expensive operations like AI API calls (e.g., `AIService.shared.generateHealthReport`), it causes redundant network requests, wasting API tokens and blocking the UI unnecessarily.
**Action:** Always guard expensive operations inside `TabView`'s `.onAppear` with a state flag (e.g., `@State private var hasLoaded = false`) to ensure they only execute once during the view's initial creation, not on every subsequent tab visit.
