## 2024-05-15 - Pairing .offset with .accessibilityHidden()
**Learning:** When visually hiding elements by moving them off-screen with .offset, VoiceOver can still focus on them.
**Action:** Always pair .offset logic with a matching .accessibilityHidden() state variable to ensure visually hidden interactive elements are ignored by screen readers.
