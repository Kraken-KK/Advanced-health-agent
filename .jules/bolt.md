## 2024-05-24 - [Avoid Redundant API Calls in SwiftUI]
**Learning:** SwiftUI `.onAppear` is called every time a view appears, including when switching tabs. For expensive operations like AI API calls, use a state variable (e.g., `hasGeneratedPlan`) to prevent re-execution.
**Action:** Always check if data is already loaded before triggering a fetch in `.onAppear`.
