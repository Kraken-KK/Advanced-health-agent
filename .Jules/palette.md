## 2026-03-04 - Swift Micro-Interactions & Accessibility
**Learning:** Implementing tiny, subtle animations using modern Swift capabilities (like custom ButtonStyles and `.symbolEffect`) combined with robust VoiceOver labels dramatically improves the native "liquid glass" UX without altering the core structure.
**Action:** Use `ButtonStyle` for injecting reusable scale and opacity states (`isPressed`), and always attach `.accessibilityLabel()` to icon-only interactive components.
