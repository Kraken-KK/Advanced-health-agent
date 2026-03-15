## 2026-03-15 - Hide off-screen elements from VoiceOver
**Learning:** When using `.offset` to visually hide elements by moving them off-screen in SwiftUI, they remain focusable by VoiceOver, causing navigation issues.
**Action:** Always pair `.offset` with `.accessibilityHidden()` bound to the same state variable to prevent VoiceOver from focusing on visually hidden elements.
