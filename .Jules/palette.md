## 2024-05-24 - Visually Hidden Views with VoiceOver

**Learning:** Hiding views visually using `.offset` (e.g., pushing them off-screen) does not automatically remove them from VoiceOver's accessibility tree. This can lead to screen readers focusing on invisible elements, causing confusion and poor UX. This was specifically observed in the `FloatingChatButton` where it was hidden via `.offset(x: 100)`.

**Action:** Always explicitly pair visual hiding modifiers like `.offset` or `.opacity(0)` with `.accessibilityHidden()` bound to the same state to ensure VoiceOver behavior correctly reflects the visual state of the application.
