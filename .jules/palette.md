## 2026-04-03 - Keyboard Navigation and Sensory Feedback Enhancements

**Learning:** Enhancing text field navigation using `@FocusState`, `.submitLabel`, and `.onSubmit` significantly improves keyboard UX on iOS by allowing seamless transitions between fields without requiring users to tap manually. Additionally, using modern Swift features like `.sensoryFeedback` and `.symbolEffect` enables delightful micro-interactions without the need to manually invoke `HapticsManager`. Since `.offset` hides the floating chat button instead of completely replacing it, we must ensure VoiceOver does not focus on it using `.accessibilityHidden(isExpanded)`.

**Action:** Whenever introducing multi-step forms in SwiftUI, I should automatically implement `FocusState` flows. For micro-interactions, I will prefer `.sensoryFeedback` and `.symbolEffect` modifiers over direct haptic method calls, ensuring components always remain fully accessible using dynamic labels or `.accessibilityHidden()`.
