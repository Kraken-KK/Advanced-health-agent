
## 2026-04-03 - Accessibility for Hidden offset elements & Keyboard submission
**Learning:** In SwiftUI, offsetting a view off-screen doesn't hide it from VoiceOver. Additionally, text fields for chat benefit from keyboard submit actions instead of only tapping "send".
**Action:** Always use `.accessibilityHidden(true)` on views visually hidden via offset. Use `.submitLabel(.send)` and `.onSubmit` for primary action text fields to improve software keyboard UX.
