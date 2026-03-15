## 2024-03-15 - Palette Micro UI and Accessibility Enhancements

**Learning:** When using `.offset` to visually hide elements in SwiftUI, VoiceOver may still focus on them. Also, leveraging native `.symbolEffect` with `variableColor` creates a highly appealing micro-interaction for AI context markers without adding visual noise.
**Action:** Always pair `.offset()` with `.accessibilityHidden()` bound to the same state when moving elements off-screen. Implement native symbol effects like `.symbolEffect(.variableColor.iterative, options: .repeating)` to enhance polish on non-obtrusive UI indicators instead of using custom animations.
