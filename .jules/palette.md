## 2026-03-12 - VoiceOver on visually hidden elements
**Learning:** When visually hiding views using .offset (moving them off-screen), they are still accessible to VoiceOver.
**Action:** Always pair .offset for visually hiding with .accessibilityHidden() bound to the same state variable.
