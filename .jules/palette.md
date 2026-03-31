## 2026-03-31 - Modern Swift UI interactions

**Learning:** Replaced manual `HapticsManager.shared.impact()` calls with SwiftUI's built-in declarative `.sensoryFeedback()` modifier for better integration and micro-UX interactions in modern iOS app environments. Added `.submitLabel(.send)` with `.onSubmit` to `TextField` to allow users to trigger primary actions directly from the keyboard without relying entirely on a separate submit button.
**Action:** Always prefer the native declarative iOS 17 modifiers (`.sensoryFeedback` and `.onSubmit`) for new projects, unless specific legacy APIs (like custom manager classes) are strictly required.
