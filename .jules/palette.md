## 2026-03-30 - Modern Swift Micro UX Improvements

**Learning:** When creating seamless input forms in SwiftUI, leveraging `@FocusState` with an enum and chaining `.submitLabel` with `.onSubmit` enables intuitive keyboard navigation without altering the core visual design. Additionally, for interactive elements like floating buttons, replacing explicit haptic manager calls with modern iOS 17 `.sensoryFeedback` tied to state changes, combined with subtle spring-animated `.scaleEffect`, drastically improves the micro-interaction feel with minimal code. Using `.foregroundStyle` over the deprecated `.foregroundColor` ensures compatibility with modern `ShapeStyle` APIs.

**Action:** In future UX polish tasks, always check if explicit haptics can be replaced with `.sensoryFeedback`, and utilize `@FocusState` chaining for any multi-input forms to improve accessibility and user flow natively.
