## 2026-04-06 - Modern SwiftUI Micro-Interactions

**Learning:** When adding micro-interactions to SwiftUI views, modern iOS 17+ APIs like `.symbolEffect` and `.sensoryFeedback` provide a more declarative and robust way to handle animations and haptics compared to legacy, custom wrapper classes like `HapticsManager.shared.impact`.

**Action:** Prefer using `.symbolEffect` for state-driven SF Symbol animations and `.sensoryFeedback` for haptics to align with modern SwiftUI capabilities, while keeping enhancements under 50 lines and maintaining accessibility (e.g., using `.accessibilityHidden` when elements are moved off-screen).
