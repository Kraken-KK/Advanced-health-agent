## 2024-03-19 - Combining Visual Hiding with Accessibility
**Learning:** When using visual hiding techniques in SwiftUI (like `.offset(x: isExpanded ? 100 : 0)`), the element remains accessible to VoiceOver.
**Action:** Always pair visual offsets that hide views with `.accessibilityHidden(isExpanded)` bound to the same state variable to ensure VoiceOver doesn't focus on off-screen elements.
