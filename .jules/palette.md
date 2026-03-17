## 2024-05-24 - Enhance AI Symbol Animations and Improve Accessibility

**Learning:** AI-related symbols like sparkles benefit from continuous subtle animations, such as `.symbolEffect(.variableColor.iterative, options: .repeating)`, to create a more dynamic feel. Also, elements moving out of the screen using offset modifiers must explicitly set `.accessibilityHidden()` bound to the same state to avoid issues with VoiceOver users.

**Action:** Whenever working with visually hidden elements or AI indicators, immediately apply VoiceOver checks and utilize native `.symbolEffect` micro-animations for an elevated user experience.
