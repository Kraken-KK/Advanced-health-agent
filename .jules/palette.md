## 2024-10-25 - Glassmorphism UI Form Validation & Icon-only Buttons
**Learning:** In the glassmorphism design system, standard `disabled()` states do not visually indicate inactivity on custom form buttons. Icon-only buttons lack VoiceOver labels.
**Action:** Always explicitly pair `.disabled()` with `.opacity()` or color changes on custom form buttons to ensure clear visual feedback. Always apply `.accessibilityLabel()` to icon-only buttons for VoiceOver support.
