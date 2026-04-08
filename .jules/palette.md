## 2026-04-08 - Hiding Views for VoiceOver
**Learning:** Visually hiding a view using `.offset` does not automatically hide it from VoiceOver.
**Action:** Always apply `.accessibilityHidden` when moving a view off-screen rather than relying solely on visual offset.
