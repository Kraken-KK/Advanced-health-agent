## 2026-04-05 - VoiceOver Context for Offset Elements
**Learning:** Visually hiding elements using `.offset` in SwiftUI (like pushing a chat button off-screen) leaves them reachable by VoiceOver, causing confusion as users interact with hidden UI.
**Action:** Always pair visual hiding techniques like `.offset` or `.opacity(0)` with `.accessibilityHidden(true)` to ensure VoiceOver correctly ignores the element.
